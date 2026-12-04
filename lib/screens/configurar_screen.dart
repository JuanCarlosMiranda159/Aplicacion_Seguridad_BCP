import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';
import '../widgets/encabezado_curvo.dart';
import 'login_screen.dart';

class ConfigurarScreen extends StatelessWidget {
  const ConfigurarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: Text('No hay una sesión activa.')),
      );
    }

    final referenciaUsuario = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid);

    final referenciaTarjetas = referenciaUsuario.collection('tarjetas');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const EncabezadoCurvo(
              titulo: 'Configurar',
              subtitulo: 'Administra tu cuenta y seguridad',
            ),
            Expanded(
              child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: referenciaUsuario.snapshots(),
                builder: (context, perfilSnapshot) {
                  if (perfilSnapshot.hasError) {
                    return const Center(
                      child: Text('Error al cargar los datos del perfil.'),
                    );
                  }

                  if (!perfilSnapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: azulBCP),
                    );
                  }

                  final perfil = perfilSnapshot.data!.data();

                  if (perfil == null) {
                    return const Center(
                      child: Text('No se encontraron los datos del usuario.'),
                    );
                  }

                  final nombre =
                      perfil['nombre']?.toString() ?? 'Usuario J-BCP';
                  final dniUltimos3 =
                      perfil['dniUltimos3']?.toString() ?? '***';

                  return ListView(
                    padding: const EdgeInsets.all(22),
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: Color(0xFFEAF1FA),
                          child: Icon(Icons.person, color: azulBCP, size: 48),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: Text(
                          nombre,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: azulBCP,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Center(
                        child: Text(
                          'Usuario de J-BCP',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 30),

                      const Text(
                        'Mi cuenta',
                        style: TextStyle(
                          color: azulBCP,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      opcion(
                        icono: Icons.badge_outlined,
                        titulo: 'Documento de identidad',
                        subtitulo: 'DNI: *****$dniUltimos3',
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Mis tarjetas',
                        style: TextStyle(
                          color: azulBCP,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: referenciaTarjetas.snapshots(),
                        builder: (context, tarjetasSnapshot) {
                          if (tarjetasSnapshot.hasError) {
                            return const Text(
                              'No se pudieron cargar las tarjetas.',
                            );
                          }

                          if (!tarjetasSnapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(color: azulBCP),
                            );
                          }

                          final tarjetas = tarjetasSnapshot.data!.docs;

                          if (tarjetas.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF1FA),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'Todavía no tienes tarjetas registradas.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: azulBCP),
                              ),
                            );
                          }

                          return Column(
                            children: tarjetas.map((tarjetaDoc) {
                              final tarjeta = tarjetaDoc.data();

                              final nombreTarjeta =
                                  tarjeta['nombre']?.toString() ??
                                  'Tarjeta BCP';

                              final ultimosDigitos =
                                  tarjeta['ultimosDigitos']?.toString() ??
                                  '****';

                              final titular =
                                  tarjeta['titular']?.toString() ??
                                  'Sin titular';

                              final saldo = tarjeta['saldo'] is num
                                  ? (tarjeta['saldo'] as num).toDouble()
                                  : 0.0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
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
                                    const CircleAvatar(
                                      backgroundColor: Color(0xFFEAF1FA),
                                      child: Icon(
                                        Icons.credit_card,
                                        color: azulBCP,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            nombreTarjeta,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: azulBCP,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '**** $ultimosDigitos',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            'Titular: $titular',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Saldo: S/ ${saldo.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              color: azulBCP,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Seguridad',
                        style: TextStyle(
                          color: azulBCP,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      opcion(
                        icono: Icons.lock_outline,
                        titulo: 'Contraseña de acceso',
                        subtitulo: 'Cambiar tu clave de 6 dígitos',
                        onTap: () => cambiarContrasena(context),
                      ),

                      opcion(
                        icono: Icons.notifications_outlined,
                        titulo: 'Notificaciones',
                        subtitulo: 'Alertas de operaciones',
                      ),

                      const SizedBox(height: 25),

                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'J-BCP es un prototipo académico. '
                          'Los saldos y movimientos son simulados '
                          'y no modifican una cuenta bancaria real.',
                          style: TextStyle(
                            color: azulBCP,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // CERRAR SESION
                      opcion(
                        icono: Icons.logout,
                        titulo: 'Cerrar sesión',
                        subtitulo: 'Salir de tu cuenta J-BCP',
                        onTap: () => cerrarSesion(context),
                      ),

                      const SizedBox(height: 20),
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

  // CAMBIAR CONTRASEÑA
  static Future<void> cambiarContrasena(BuildContext context) async {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) return;

    final actualController = TextEditingController();
    final nuevaController = TextEditingController();
    final confirmarController = TextEditingController();

    bool guardando = false;
    String mensaje = '';

    final referencia = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid);

    String generarHash(String uid, String clave) {
      return sha256.convert(utf8.encode('$uid:$clave')).toString();
    }

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, actualizarDialogo) {
              return AlertDialog(
                title: const Text(
                  'Cambiar contraseña',
                  style: TextStyle(color: azulBCP, fontWeight: FontWeight.bold),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Ingresa tu clave actual y registra una nueva contraseña.',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 18),

                      TextField(
                        controller: actualController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Contraseña actual',
                          prefixIcon: Icon(Icons.lock_outline),
                          counterText: '',
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: nuevaController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Nueva contraseña',
                          prefixIcon: Icon(Icons.lock),
                          counterText: '',
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: confirmarController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_reset),
                          counterText: '',
                        ),
                      ),

                      if (mensaje.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          mensaje,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: guardando
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancelar'),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azulBCP,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: guardando
                        ? null
                        : () async {
                            final actual = actualController.text.trim();
                            final nueva = nuevaController.text.trim();
                            final confirmar = confirmarController.text.trim();

                            if (!RegExp(r'^\d{6}$').hasMatch(actual) ||
                                !RegExp(r'^\d{6}$').hasMatch(nueva)) {
                              actualizarDialogo(() {
                                mensaje =
                                    'Las contraseñas deben tener 6 dígitos.';
                              });
                              return;
                            }

                            if (nueva != confirmar) {
                              actualizarDialogo(() {
                                mensaje =
                                    'Las nuevas contraseñas no coinciden.';
                              });
                              return;
                            }

                            if (actual == nueva) {
                              actualizarDialogo(() {
                                mensaje =
                                    'La nueva contraseña debe ser diferente.';
                              });
                              return;
                            }

                            actualizarDialogo(() {
                              guardando = true;
                              mensaje = '';
                            });

                            try {
                              final documento = await referencia.get();
                              final datos = documento.data();

                              if (datos == null) {
                                throw Exception('Usuario no encontrado');
                              }

                              final hashGuardado = datos['claveHash']
                                  ?.toString();

                              if (hashGuardado !=
                                  generarHash(usuario.uid, actual)) {
                                if (dialogContext.mounted) {
                                  actualizarDialogo(() {
                                    guardando = false;
                                    mensaje =
                                        'La contraseña actual es incorrecta.';
                                  });
                                }
                                return;
                              }

                              await referencia.update({
                                'claveHash': generarHash(usuario.uid, nueva),
                              });

                              if (!dialogContext.mounted) return;

                              Navigator.of(dialogContext).pop();

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Contraseña actualizada correctamente.',
                                    ),
                                    backgroundColor: azulBCP,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (dialogContext.mounted) {
                                actualizarDialogo(() {
                                  guardando = false;
                                  mensaje =
                                      'No se pudo actualizar la contraseña.';
                                });
                              }
                            }
                          },
                    child: guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Guardar'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      actualController.dispose();
      nuevaController.dispose();
      confirmarController.dispose();
    }
  }

  // CERRAR SESION
  static Future<void> cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Cerrar sesión',
            style: TextStyle(color: azulBCP, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            '¿Estás seguro de que deseas salir de tu cuenta J-BCP?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: azulBCP,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !context.mounted) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo cerrar la sesión. Inténtalo nuevamente.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // OPCIONES
  static Widget opcion({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icono, color: azulBCP, size: 27),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitulo,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
