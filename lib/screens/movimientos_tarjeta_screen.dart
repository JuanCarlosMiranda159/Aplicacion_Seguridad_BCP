import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';

class MovimientosTarjetaScreen extends StatelessWidget {
  final String tarjetaId;
  final String nombreTarjeta;
  final String ultimosDigitos;

  const MovimientosTarjetaScreen({
    super.key,
    required this.tarjetaId,
    required this.nombreTarjeta,
    required this.ultimosDigitos,
  });

  CollectionReference<Map<String, dynamic>>? get referenciaMovimientos {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return null;

    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('tarjetas')
        .doc(tarjetaId)
        .collection('movimientos');
  }

  @override
  Widget build(BuildContext context) {
    final movimientos = referenciaMovimientos;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 25, 22, 28),
              decoration: const BoxDecoration(
                color: azulBCP,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Movimientos de tarjeta',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    nombreTarjeta,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '**** **** **** $ultimosDigitos',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: movimientos == null
                  ? const Center(child: Text('No hay una sesión activa.'))
                  : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: movimientos.snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Error de Firebase:\n${snapshot.error}',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }

                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(color: azulBCP),
                          );
                        }

                        final documentos = snapshot.data?.docs ?? [];

                        documentos.sort((a, b) {
                          final fechaA = a.data()['fecha'] as Timestamp?;
                          final fechaB = b.data()['fecha'] as Timestamp?;

                          if (fechaA == null) return 1;
                          if (fechaB == null) return -1;

                          return fechaB.compareTo(fechaA);
                        });

                        if (documentos.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(25),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    color: Colors.grey,
                                    size: 65,
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    'Todavía no hay movimientos',
                                    style: TextStyle(
                                      color: azulBCP,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Cuando realices una operación de prueba, '
                                    'aparecerá registrada aquí.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            const Text(
                              'Historial de operaciones',
                              style: TextStyle(
                                color: azulBCP,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 18),
                            ...documentos.map((documento) {
                              final datos = documento.data();

                              final tipo =
                                  datos['tipo']?.toString() ?? 'Operación';
                              final comercio =
                                  datos['comercio']?.toString() ?? 'Movimiento';
                              final monto =
                                  (datos['monto'] as num?)?.toDouble() ?? 0;
                              final estado =
                                  datos['estado']?.toString() ?? 'Pendiente';
                              final fecha = datos['fecha'] as Timestamp?;

                              final colorEstado =
                                  estado == 'Autorizada' ||
                                      estado == 'Autorizado'
                                  ? Colors.green
                                  : estado == 'Rechazada' ||
                                        estado == 'Rechazado' ||
                                        estado == 'Bloqueado'
                                  ? Colors.red
                                  : Colors.orange;

                              final fechaTexto = fecha == null
                                  ? 'Fecha pendiente'
                                  : MaterialLocalizations.of(
                                      context,
                                    ).formatMediumDate(fecha.toDate());

                              return Container(
                                margin: const EdgeInsets.only(bottom: 13),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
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
                                        tipo == 'Retiro'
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
                                          const SizedBox(height: 6),
                                          Text(
                                            estado,
                                            style: TextStyle(
                                              color: colorEstado,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (datos['motivo'] != null) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              datos['motivo'].toString(),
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
                                      '- S/${monto.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: azulBCP,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
