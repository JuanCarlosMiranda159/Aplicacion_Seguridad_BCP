import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'constants/app_colors.dart';
import 'screens/limite_alerta_screen.dart';
import 'screens/bloqueo_horario_screen.dart';
import 'screens/operaciones_screen.dart';
import 'screens/configurar_screen.dart';
import 'screens/alerta_screen.dart';
import 'screens/verificacion_screen.dart';
import 'screens/resultado_screen.dart';
import 'screens/agregar_tarjeta_screen.dart';
import 'screens/movimientos_tarjeta_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  bool procesandoCompra = false;
  String? tarjetaSeleccionadaId;

  final TextEditingController montoController = TextEditingController(
    text: '650',
  );

  DocumentReference<Map<String, dynamic>>? get referenciaUsuario {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) return null;

    return FirebaseFirestore.instance.collection('usuarios').doc(usuario.uid);
  }

  CollectionReference<Map<String, dynamic>>? get referenciaTarjetas {
    return referenciaUsuario?.collection('tarjetas');
  }

  @override
  void initState() {
    super.initState();
    inicializarTarjeta();
  }

  Future<void> inicializarTarjeta() async {
    try {
      final referencia = referenciaTarjetas;
      if (referencia == null) return;

      final tarjetas = await referencia.get();

      if (tarjetas.docs.isEmpty) {
        final nuevaTarjeta = await referencia.add({
          'nombre': 'Débito Clásica BCP',
          'ultimosDigitos': '9020',
          'titular': 'CARLOS MIRANDA',
          'activa': true,
          'limiteAlerta': 500.0,
          'horarioBloqueo': '23:00 - 06:00',
          'otpActivado': true,
          'saldo': 5000.00,
          'fechaRegistro': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        setState(() {
          tarjetaSeleccionadaId = nuevaTarjeta.id;
        });
      } else {
        final batch = FirebaseFirestore.instance.batch();
        bool hayCambios = false;

        for (final documento in tarjetas.docs) {
          final datos = documento.data();
          final actualizaciones = <String, dynamic>{};

          if (datos['saldo'] == null) {
            actualizaciones['saldo'] = 5000.00;
          }

          if (datos['limiteAlerta'] == null) {
            actualizaciones['limiteAlerta'] = 500.0;
          }

          if (datos['horarioBloqueo'] == null) {
            actualizaciones['horarioBloqueo'] = '23:00 - 06:00';
          }

          if (datos['otpActivado'] == null) {
            actualizaciones['otpActivado'] = true;
          }

          if (actualizaciones.isNotEmpty) {
            batch.update(documento.reference, actualizaciones);
            hayCambios = true;
          }
        }

        if (hayCambios) {
          await batch.commit();
        }

        if (!mounted) return;

        setState(() {
          tarjetaSeleccionadaId = tarjetas.docs.first.id;
        });
      }
    } catch (e) {
      debugPrint('Error al inicializar tarjeta: $e');
    }
  }

  Future<void> agregarTarjeta() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AgregarTarjetaScreen()),
    );

    if (!mounted) return;

    if (resultado == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarjeta agregada correctamente.')),
      );
    }
  }

  void abrirMovimientos({
    required String tarjetaId,
    required String nombreTarjeta,
    required String ultimosDigitos,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovimientosTarjetaScreen(
          tarjetaId: tarjetaId,
          nombreTarjeta: nombreTarjeta,
          ultimosDigitos: ultimosDigitos,
        ),
      ),
    );
  }

  Future<void> abrirLimiteAlerta(String tarjetaId, double limiteActual) async {
    final resultado = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (context) => LimiteAlertaScreen(limiteActual: limiteActual),
      ),
    );

    if (!mounted || resultado == null) return;

    try {
      await referenciaTarjetas!.doc(tarjetaId).update({
        'limiteAlerta': resultado,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Límite guardado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al guardar límite: $e')));
    }
  }

  Future<void> abrirBloqueoHorario(
    String tarjetaId,
    String horarioActual,
  ) async {
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            BloqueoHorarioScreen(horarioActual: horarioActual),
      ),
    );

    if (!mounted || resultado == null) return;

    try {
      await referenciaTarjetas!.doc(tarjetaId).update({
        'horarioBloqueo': resultado,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Horario guardado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al guardar horario: $e')));
    }
  }

  int convertirMinutos(String hora) {
    final partes = hora.split(':');
    if (partes.length != 2) return 0;

    final horas = int.tryParse(partes[0]) ?? 0;
    final minutos = int.tryParse(partes[1]) ?? 0;

    return horas * 60 + minutos;
  }

  bool estaDentroDelHorarioBloqueado(String horario) {
    final partes = horario.split(' - ');
    if (partes.length != 2) return false;

    final inicio = convertirMinutos(partes[0]);
    final fin = convertirMinutos(partes[1]);

    final ahora = TimeOfDay.now();
    final minutosActuales = ahora.hour * 60 + ahora.minute;

    if (inicio < fin) {
      return minutosActuales >= inicio && minutosActuales < fin;
    }

    return minutosActuales >= inicio || minutosActuales < fin;
  }

  Future<Map<String, dynamic>> registrarMovimiento({
    required String tarjetaId,
    required double monto,
    required bool autorizada,
    required String motivo,
  }) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      throw Exception('No existe una sesión activa.');
    }

    final tarjetaRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('tarjetas')
        .doc(tarjetaId);

    final movimientoRef = tarjetaRef.collection('movimientos').doc();

    return await FirebaseFirestore.instance.runTransaction((transaction) async {
      final tarjetaSnapshot = await transaction.get(tarjetaRef);

      if (!tarjetaSnapshot.exists) {
        throw Exception('La tarjeta ya no existe.');
      }

      final datos = tarjetaSnapshot.data() ?? {};
      final saldoActual = (datos['saldo'] as num?)?.toDouble() ?? 5000.00;

      bool compraAutorizada = autorizada;
      String motivoFinal = motivo;
      double nuevoSaldo = saldoActual;

      if (compraAutorizada) {
        if (monto > saldoActual) {
          compraAutorizada = false;
          motivoFinal = 'Saldo insuficiente';
        } else {
          nuevoSaldo = saldoActual - monto;
        }
      }

      transaction.update(tarjetaRef, {'saldo': nuevoSaldo});

      transaction.set(movimientoRef, {
        'tipo': 'Compra',
        'comercio': 'Compra simulada',
        'monto': monto,
        'estado': compraAutorizada ? 'Autorizada' : 'Rechazada',
        'motivo': motivoFinal,
        'fecha': FieldValue.serverTimestamp(),
      });

      return {
        'autorizada': compraAutorizada,
        'motivo': motivoFinal,
        'saldo': nuevoSaldo,
      };
    });
  }

  Future<void> simularIntentoCompra(String tarjetaId) async {
    if (procesandoCompra) return;

    final montoOperacion = double.tryParse(montoController.text.trim());

    if (montoOperacion == null || montoOperacion <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa un monto válido.')));
      return;
    }

    setState(() {
      procesandoCompra = true;
    });

    try {
      final referencia = referenciaTarjetas?.doc(tarjetaId);

      if (referencia == null) {
        throw Exception('No se encontró la tarjeta.');
      }

      final tarjeta = await referencia.get();

      if (!tarjeta.exists) {
        throw Exception('La tarjeta ya no existe.');
      }

      final datos = tarjeta.data() ?? {};

      if (datos['activa'] == false) {
        throw Exception('La tarjeta está desactivada.');
      }

      final limiteAlerta = (datos['limiteAlerta'] as num?)?.toDouble() ?? 500.0;

      final horarioBloqueo =
          datos['horarioBloqueo'] as String? ?? '23:00 - 06:00';

      final otpActivado = datos['otpActivado'] as bool? ?? true;

      if (estaDentroDelHorarioBloqueado(horarioBloqueo)) {
        final registro = await registrarMovimiento(
          tarjetaId: tarjetaId,
          monto: montoOperacion,
          autorizada: false,
          motivo: 'Operación dentro del horario bloqueado',
        );

        if (!mounted) return;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultadoScreen(
              autorizada: registro['autorizada'] as bool,
              montoOperacion: montoOperacion,
            ),
          ),
        );

        return;
      }

      bool autorizada = true;
      String motivo = 'Compra autorizada';

      if (montoOperacion > limiteAlerta && otpActivado) {
        final continuar = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => AlertaScreen(
              montoOperacion: montoOperacion,
              limiteConfigurado: limiteAlerta,
            ),
          ),
        );

        if (!mounted) return;

        if (continuar == true) {
          final verificacion = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const VerificacionScreen()),
          );

          if (!mounted) return;

          autorizada = verificacion == true;

          motivo = autorizada
              ? 'Compra autorizada mediante verificación'
              : 'Verificación no completada';
        } else {
          autorizada = false;
          motivo = 'Compra rechazada desde la alerta';
        }
      } else if (montoOperacion > limiteAlerta && !otpActivado) {
        autorizada = false;
        motivo = 'Verificación OTP desactivada';
      }

      final registro = await registrarMovimiento(
        tarjetaId: tarjetaId,
        monto: montoOperacion,
        autorizada: autorizada,
        motivo: motivo,
      );

      autorizada = registro['autorizada'] as bool;
      motivo = registro['motivo'] as String;

      if (!mounted) return;

      if (motivo == 'Saldo insuficiente') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saldo insuficiente. La compra fue rechazada.'),
          ),
        );
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultadoScreen(
            autorizada: autorizada,
            montoOperacion: montoOperacion,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en la compra simulada: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          procesandoCompra = false;
        });
      }
    }
  }

  void abrirOperaciones() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OperacionesScreen()),
    );
  }

  void abrirConfigurar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ConfigurarScreen()),
    );
  }

  @override
  void dispose() {
    montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tarjetas = referenciaTarjetas;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(25, 18, 25, 22),
              decoration: const BoxDecoration(
                color: azulBCP,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'J-BCP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Hola, Carlos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Protege tus operaciones con tarjeta',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reglas activas',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: azulBCP,
                      ),
                    ),

                    const SizedBox(height: 15),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: tarjetas?.snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text(
                            'No se pudieron cargar las tarjetas.',
                          );
                        }

                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(color: azulBCP),
                          );
                        }

                        final documentos = snapshot.data!.docs;

                        if (documentos.isEmpty) {
                          return const Text('No hay tarjetas disponibles.');
                        }

                        // Selección segura: evita el error de firstWhere.
                        final indiceSeleccionado = documentos.indexWhere(
                          (doc) => doc.id == tarjetaSeleccionadaId,
                        );

                        final seleccion = indiceSeleccionado >= 0
                            ? documentos[indiceSeleccionado]
                            : documentos[0];

                        final datos = seleccion.data();

                        final limite =
                            (datos['limiteAlerta'] as num?)?.toDouble() ??
                            500.0;

                        final horario =
                            datos['horarioBloqueo'] as String? ??
                            '23:00 - 06:00';

                        return Column(
                          children: [
                            reglaActiva(
                              icono: Icons.notifications_active_outlined,
                              titulo: 'Límite de alerta',
                              valor: 'S/${limite.toStringAsFixed(2)}',
                              onTap: () =>
                                  abrirLimiteAlerta(seleccion.id, limite),
                            ),
                            const SizedBox(height: 12),
                            reglaActiva(
                              icono: Icons.lock_clock,
                              titulo: 'Bloqueo horario',
                              valor: horario,
                              onTap: () =>
                                  abrirBloqueoHorario(seleccion.id, horario),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Configuración de: ${datos['nombre'] ?? 'Tarjeta BCP'}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Simular intento de compra',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: azulBCP,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Selecciona una tarjeta para simular una compra '
                      'y comprobar sus reglas de seguridad.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),

                    const SizedBox(height: 15),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: tarjetas?.snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text('No hay tarjetas disponibles.');
                        }

                        final documentos = snapshot.data!.docs;

                        final indice = documentos.indexWhere(
                          (doc) => doc.id == tarjetaSeleccionadaId,
                        );

                        final seleccionada = indice >= 0
                            ? documentos[indice].id
                            : documentos.first.id;

                        return DropdownButtonFormField<String>(
                          value: seleccionada,
                          decoration: InputDecoration(
                            labelText: 'Selecciona la tarjeta',
                            prefixIcon: const Icon(
                              Icons.credit_card,
                              color: azulBCP,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: documentos.map((doc) {
                            final datos = doc.data();

                            final nombre = datos['nombre'] ?? 'Tarjeta BCP';

                            final ultimos = datos['ultimosDigitos'] ?? '0000';

                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Text(
                                '$nombre - **** $ultimos',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (valor) {
                            if (valor == null) return;

                            setState(() {
                              tarjetaSeleccionadaId = valor;
                            });
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: montoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Monto de la compra (S/)',
                        prefixIcon: const Icon(
                          Icons.shopping_cart_outlined,
                          color: azulBCP,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed:
                            procesandoCompra ||
                                seleccionTarjetaVacia(tarjetaSeleccionadaId)
                            ? null
                            : () =>
                                  simularIntentoCompra(tarjetaSeleccionadaId!),
                        icon: procesandoCompra
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.security),
                        label: Text(
                          procesandoCompra ? 'PROCESANDO...' : 'SIMULAR COMPRA',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: azulBCP,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tarjetas vinculadas',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: azulBCP,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: agregarTarjeta,
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    if (tarjetas != null)
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: tarjetas.snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Text(
                              'No se pudieron cargar las tarjetas.',
                            );
                          }

                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(color: azulBCP),
                            );
                          }

                          final documentos = snapshot.data!.docs;

                          if (documentos.isEmpty) {
                            return const Text('No hay tarjetas vinculadas.');
                          }

                          return Column(
                            children: [
                              ...documentos.map((documento) {
                                final datos = documento.data();

                                final nombre =
                                    (datos['nombre'] ?? 'Tarjeta BCP')
                                        .toString();

                                final ultimos =
                                    (datos['ultimosDigitos'] ?? '0000')
                                        .toString();

                                final titular = (datos['titular'] ?? '')
                                    .toString();

                                final saldo =
                                    (datos['saldo'] as num?)?.toDouble() ??
                                    5000.00;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () {
                                      abrirMovimientos(
                                        tarjetaId: documento.id,
                                        nombreTarjeta: nombre,
                                        ultimosDigitos: ultimos,
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: azulBCP,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  nombre,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const Icon(
                                                Icons.credit_card,
                                                color: Colors.white,
                                                size: 30,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),
                                          const Text(
                                            'SALDO DISPONIBLE',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'S/ ${saldo.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 25,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          Text(
                                            '**** **** **** $ultimos',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 19,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            titular,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Text(
                                                'VER MOVIMIENTOS',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(width: 5),
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                color: Colors.white,
                                                size: 13,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),

                              if (documentos.length < 5)
                                OutlinedButton.icon(
                                  onPressed: agregarTarjeta,
                                  icon: const Icon(Icons.add),
                                  label: const Text('AGREGAR OTRA TARJETA'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: azulBCP,
                                    minimumSize: const Size(
                                      double.infinity,
                                      48,
                                    ),
                                    side: const BorderSide(color: azulBCP),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: menuBoton(
                      icono: Icons.home,
                      texto: 'Inicio',
                      seleccionado: true,
                      onTap: () {},
                    ),
                  ),
                  Expanded(
                    child: menuBoton(
                      icono: Icons.swap_horiz,
                      texto: 'Operaciones',
                      seleccionado: false,
                      onTap: abrirOperaciones,
                    ),
                  ),
                  Expanded(
                    child: menuBoton(
                      icono: Icons.settings,
                      texto: 'Configurar',
                      seleccionado: false,
                      onTap: abrirConfigurar,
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

  static bool seleccionTarjetaVacia(String? id) {
    return id == null || id.isEmpty;
  }

  static Widget reglaActiva({
    required IconData icono,
    required String titulo,
    required String valor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icono, color: azulBCP, size: 27),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              valor,
              style: const TextStyle(
                color: azulBCP,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  static Widget menuBoton({
    required IconData icono,
    required String texto,
    required bool seleccionado,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icono,
                color: seleccionado ? azulBCP : Colors.grey,
                size: 25,
              ),
              const SizedBox(height: 5),
              Text(
                texto,
                style: TextStyle(
                  color: seleccionado ? azulBCP : Colors.grey,
                  fontSize: 12,
                  fontWeight: seleccionado
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
