import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

class CrearContrasenaScreen extends StatefulWidget {
  final String nombre;
  final String dni;
  final String ultimos4;

  const CrearContrasenaScreen({
    super.key,
    required this.nombre,
    required this.dni,
    required this.ultimos4,
  });

  @override
  State<CrearContrasenaScreen> createState() => _CrearContrasenaScreenState();
}

class _CrearContrasenaScreenState extends State<CrearContrasenaScreen> {
  final claveController = TextEditingController();
  final confirmarController = TextEditingController();

  bool cargando = false;
  bool mostrarClave = false;

  @override
  void dispose() {
    claveController.dispose();
    confirmarController.dispose();
    super.dispose();
  }

  String generarHash(String uid, String clave) {
    return sha256.convert(utf8.encode('$uid:$clave')).toString();
  }

  Future<void> guardarCuenta() async {
    final clave = claveController.text.trim();
    final confirmar = confirmarController.text.trim();

    if (clave.length != 6) {
      mostrarMensaje('La clave debe tener 6 dígitos.');
      return;
    }

    if (confirmar.length != 6) {
      mostrarMensaje('Confirma tu clave de 6 dígitos.');
      return;
    }

    if (clave != confirmar) {
      mostrarMensaje('Las claves no coinciden.');
      return;
    }

    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      mostrarMensaje('No se encontró una sesión. Vuelve a registrarte.');
      return;
    }

    setState(() => cargando = true);

    try {
      final referencia = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid);

      final documento = await referencia.get();

      if (documento.exists) {
        mostrarMensaje('Esta cuenta ya está registrada.');
        return;
      }

      await referencia.set({
        'nombre': widget.nombre,
        'dniUltimos3': widget.dni.substring(5),
        'tarjetaUltimos4': widget.ultimos4,
        'claveHash': generarHash(usuario.uid, clave),
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuenta J-BCP creada correctamente.')),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } on FirebaseException catch (e) {
      mostrarMensaje('Error al guardar la cuenta: ${e.message ?? e.code}');
    } catch (e) {
      mostrarMensaje('Ocurrió un error al crear la cuenta.');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: azulBCP,
        foregroundColor: Colors.white,
        title: const Text('Crear contraseña'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              const Text(
                'Protege tu cuenta',
                style: TextStyle(
                  color: azulBCP,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Hola, ${widget.nombre}. Crea una clave de 6 dígitos '
                'para ingresar a tu aplicación J-BCP.',
                style: const TextStyle(color: Colors.black54, fontSize: 15),
              ),

              const SizedBox(height: 32),

              const Text(
                'Nueva contraseña',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: claveController,
                obscureText: !mostrarClave,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Ingresa 6 dígitos',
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

              const SizedBox(height: 24),

              const Text(
                'Confirmar contraseña',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: confirmarController,
                obscureText: !mostrarClave,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Repite tu contraseña',
                  counterText: '',
                  prefixIcon: const Icon(Icons.lock_reset),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'No compartas tu clave con otras personas.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: cargando ? null : guardarCuenta,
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
                          'CREAR CUENTA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
