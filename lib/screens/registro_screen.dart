import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';
import 'crear_contrasena_screen.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final nombreController = TextEditingController();
  final dniController = TextEditingController();
  final tarjetaController = TextEditingController();

  bool cargando = false;

  @override
  void dispose() {
    nombreController.dispose();
    dniController.dispose();
    tarjetaController.dispose();
    super.dispose();
  }

  Future<void> continuar() async {
    final nombre = nombreController.text.trim();
    final dni = dniController.text.trim();
    final tarjeta = tarjetaController.text.trim();

    if (nombre.isEmpty || nombre.length < 3) {
      mostrarMensaje('Ingresa tu nombre y apellidos.');
      return;
    }

    if (dni.length != 8) {
      mostrarMensaje('Ingresa un DNI de 8 dígitos.');
      return;
    }

    if (tarjeta.length != 16) {
      mostrarMensaje('Ingresa una tarjeta ficticia de 16 dígitos.');
      return;
    }

    setState(() => cargando = true);

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CrearContrasenaScreen(
            nombre: nombre,
            dni: dni,
            ultimos4: tarjeta.substring(12),
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      mostrarMensaje('No se pudo continuar: ${e.message ?? e.code}');
    } catch (e) {
      mostrarMensaje('Ocurrió un error al continuar.');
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
        elevation: 0,
        title: const Text('Crear cuenta'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              const Text(
                'Asocia tu tarjeta',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: azulBCP,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Ingresa tus datos para continuar con el registro '
                'de tu cuenta J-BCP.',
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),

              const SizedBox(height: 30),

              const Text(
                'Nombre y apellidos',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: nombreController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Ingresa tu nombre completo',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text('DNI', style: TextStyle(fontWeight: FontWeight.w600)),

              const SizedBox(height: 8),

              TextField(
                controller: dniController,
                keyboardType: TextInputType.number,
                maxLength: 8,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Ingresa tu DNI',
                  counterText: '',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Número de tarjeta',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: tarjetaController,
                keyboardType: TextInputType.number,
                maxLength: 16,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Ingresa los 16 dígitos',
                  counterText: '',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Utiliza datos ficticios para las pruebas. '
                'No ingreses información de una tarjeta real.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: cargando ? null : continuar,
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
                          'CONTINUAR',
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
