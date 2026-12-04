import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../inicio_screen.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final claveController = TextEditingController();

  bool cargando = false;
  bool mostrarClave = false;

  @override
  void dispose() {
    claveController.dispose();
    super.dispose();
  }

  String generarHash(String uid, String clave) {
    return sha256.convert(utf8.encode('$uid:$clave')).toString();
  }

  Future<void> ingresar() async {
    final clave = claveController.text.trim();

    if (clave.length != 6) {
      mostrarMensaje('Ingresa tu clave de 6 dígitos.');
      return;
    }

    setState(() => cargando = true);

    try {
      var usuario = FirebaseAuth.instance.currentUser;

      // Crear una sesión anónima si no existe una sesión guardada.
      if (usuario == null) {
        final credencial = await FirebaseAuth.instance.signInAnonymously();
        usuario = credencial.user;
      }

      if (usuario == null) {
        mostrarMensaje('No se pudo identificar la cuenta.');
        return;
      }

      final documento = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid)
          .get();

      if (!documento.exists) {
        mostrarMensaje(
          'No hay una cuenta registrada en este dispositivo. Crea una cuenta.',
        );
        return;
      }

      final datos = documento.data();

      if (datos == null || datos['claveHash'] == null) {
        mostrarMensaje('No se encontraron los datos de acceso.');
        return;
      }

      final hashIngresado = generarHash(usuario.uid, clave);
      final hashGuardado = datos['claveHash'] as String;

      if (hashIngresado != hashGuardado) {
        claveController.clear();
        mostrarMensaje('La contraseña ingresada es incorrecta.');
        return;
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const InicioScreen()),
      );
    } on FirebaseAuthException catch (e) {
      mostrarMensaje('Error de autenticación: ${e.message ?? e.code}');
    } on FirebaseException catch (e) {
      mostrarMensaje('Error de conexión: ${e.message ?? e.code}');
    } catch (e) {
      mostrarMensaje('Ocurrió un error al ingresar.');
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void abrirRegistro() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistroScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 35),

                const Text(
                  'BCP',
                  style: TextStyle(
                    color: azulBCP,
                    fontSize: 58,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Bienvenido a J-BCP',
                  style: TextStyle(
                    color: azulBCP,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Ingresa tu clave de seguridad',
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),

                const SizedBox(height: 35),

                TextField(
                  controller: claveController,
                  obscureText: !mostrarClave,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: '••••••',
                    counterText: '',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        mostrarClave ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          mostrarClave = !mostrarClave;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: cargando ? null : ingresar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azulBCP,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'INGRESAR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: abrirRegistro,
                  child: const Text(
                    '¿No tienes cuenta? Crear cuenta',
                    style: TextStyle(
                      color: azulBCP,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
