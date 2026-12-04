import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';
import '../widgets/encabezado_curvo.dart';

class OperacionesScreen extends StatefulWidget {
  const OperacionesScreen({super.key});

  @override
  State<OperacionesScreen> createState() => _OperacionesScreenState();
}

class _OperacionesScreenState extends State<OperacionesScreen> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? tarjetasSub;

  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  movimientosSubs = {};

  final Map<String, List<Map<String, dynamic>>> movimientosPorTarjeta = {};
  final Map<String, Map<String, dynamic>> datosTarjetas = {};

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    escucharTarjetas();
  }

  void escucharTarjetas() {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      setState(() {
        cargando = false;
        error = 'No hay una sesión activa.';
      });
      return;
    }

    final referencia = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('tarjetas');

    tarjetasSub = referencia.snapshots().listen(
      (snapshot) {
        final idsActuales = snapshot.docs.map((doc) => doc.id).toSet();

        // Eliminar escuchas de tarjetas que ya no existen.
        for (final id in movimientosSubs.keys.toList()) {
          if (!idsActuales.contains(id)) {
            movimientosSubs[id]?.cancel();
            movimientosSubs.remove(id);
            movimientosPorTarjeta.remove(id);
            datosTarjetas.remove(id);
          }
        }

        // Obtener todas las tarjetas del usuario.
        for (final tarjeta in snapshot.docs) {
          final tarjetaId = tarjeta.id;

          datosTarjetas[tarjetaId] = tarjeta.data();

          if (!movimientosSubs.containsKey(tarjetaId)) {
            escucharMovimientos(tarjetaId);
          }
        }

        if (mounted) {
          setState(() {
            cargando = false;
            error = null;
          });
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            cargando = false;
            error = 'Error al consultar las tarjetas: $e';
          });
        }
      },
    );
  }

  void escucharMovimientos(String tarjetaId) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return;

    final referencia = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('tarjetas')
        .doc(tarjetaId)
        .collection('movimientos');

    movimientosPorTarjeta[tarjetaId] = [];

    movimientosSubs[tarjetaId] = referencia.snapshots().listen(
      (snapshot) {
        if (!mounted) return;

        setState(() {
          movimientosPorTarjeta[tarjetaId] = snapshot.docs.map((doc) {
            final datos = doc.data();

            return {
              ...datos,
              'tarjetaNombre':
                  datosTarjetas[tarjetaId]?['nombre'] ?? 'Tarjeta BCP',
              'tarjetaDigitos':
                  datosTarjetas[tarjetaId]?['ultimosDigitos'] ?? '----',
            };
          }).toList();
        });
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            error = 'Error al consultar los movimientos: $e';
          });
        }
      },
    );
  }

  bool esAutorizada(String estado) {
    final valor = estado.toLowerCase();

    return [
      'autorizada',
      'autorizado',
      'verificada',
      'aprobada',
      'aprobado',
    ].contains(valor);
  }

  bool esRechazada(String estado) {
    final valor = estado.toLowerCase();

    return [
      'rechazada',
      'rechazado',
      'bloqueado',
      'restringida',
    ].contains(valor);
  }

  @override
  void dispose() {
    tarjetasSub?.cancel();

    for (final sub in movimientosSubs.values) {
      sub.cancel();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todos = movimientosPorTarjeta.values
        .expand((lista) => lista)
        .toList();

    todos.sort((a, b) {
      final fechaA = a['fecha'] as Timestamp?;
      final fechaB = b['fecha'] as Timestamp?;

      if (fechaA == null) return 1;
      if (fechaB == null) return -1;

      return fechaB.compareTo(fechaA);
    });

    final autorizadas = todos.where((m) {
      return esAutorizada(m['estado']?.toString() ?? '');
    }).toList();

    final rechazadas = todos.where((m) {
      return esRechazada(m['estado']?.toString() ?? '');
    }).toList();

    final total = autorizadas.fold<double>(
      0,
      (suma, m) => suma + ((m['monto'] as num?)?.toDouble() ?? 0),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const EncabezadoCurvo(
              titulo: 'Operaciones',
              subtitulo: 'Consulta la actividad de tus tarjetas',
            ),

            Expanded(
              child: cargando
                  ? const Center(
                      child: CircularProgressIndicator(color: azulBCP),
                    )
                  : error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(error!, textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'Resumen de operaciones',
                          style: TextStyle(
                            color: azulBCP,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            Expanded(
                              child: resumen(
                                'Total autorizado',
                                'S/${total.toStringAsFixed(2)}',
                                Icons.account_balance_wallet,
                                azulBCP,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: resumen(
                                'Autorizadas',
                                '${autorizadas.length}',
                                Icons.check_circle_outline,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: resumen(
                                'Rechazadas',
                                '${rechazadas.length}',
                                Icons.cancel_outlined,
                                Colors.red,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          'Movimientos recientes',
                          style: TextStyle(
                            color: azulBCP,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        if (todos.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(30),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Todavía no hay operaciones',
                                  style: TextStyle(
                                    color: azulBCP,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Las operaciones registradas en tus '
                                  'tarjetas aparecerán aquí.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        else
                          ...todos.map((m) {
                            final tipo = m['tipo']?.toString() ?? 'Operación';
                            final comercio =
                                m['comercio']?.toString() ?? 'Movimiento';
                            final estado =
                                m['estado']?.toString() ?? 'Pendiente';
                            final monto = (m['monto'] as num?)?.toDouble() ?? 0;
                            final fecha = m['fecha'] as Timestamp?;

                            final autorizada = esAutorizada(estado);
                            final rechazada = esRechazada(estado);

                            final colorEstado = autorizada
                                ? Colors.green
                                : rechazada
                                ? Colors.red
                                : Colors.orange;

                            String fechaTexto = 'Fecha pendiente';

                            if (fecha != null) {
                              final date = fecha.toDate();
                              final dia = MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(date);
                              final hora = TimeOfDay.fromDateTime(
                                date,
                              ).format(context);

                              fechaTexto = '$dia - $hora';
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 13),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEAF1FA),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      tipo.toLowerCase() == 'retiro'
                                          ? Icons.atm
                                          : Icons.shopping_bag_outlined,
                                      color: azulBCP,
                                      size: 25,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comercio,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          fechaTexto,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          '${m['tarjetaNombre']} •••• ${m['tarjetaDigitos']}',
                                          style: const TextStyle(
                                            color: azulBCP,
                                            fontSize: 11,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          estado,
                                          style: TextStyle(
                                            color: colorEstado,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        if (m['motivo'] != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            m['motivo'].toString(),
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Text(
                                    '${autorizada ? '-' : ''} S/${monto.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: autorizada
                                          ? azulBCP
                                          : rechazada
                                          ? Colors.red
                                          : Colors.orange,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline, color: azulBCP),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'J-BCP muestra los movimientos '
                                  'registrados dentro de esta aplicación. '
                                  'No consulta directamente las '
                                  'operaciones reales del BCP.',
                                  style: TextStyle(
                                    color: azulBCP,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget resumen(String titulo, String valor, IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FA),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Icon(icono, color: color, size: 23),
          const SizedBox(height: 8),
          Text(
            valor,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
