import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';

class AgregarTarjetaScreen extends StatefulWidget {
  const AgregarTarjetaScreen({super.key});

  @override
  State<AgregarTarjetaScreen> createState() => _AgregarTarjetaScreenState();
}

class _AgregarTarjetaScreenState extends State<AgregarTarjetaScreen> {
  final nombreController = TextEditingController();
  final numeroController = TextEditingController();
  final titularController = TextEditingController();

  bool guardando = false;

  Future<void> guardarTarjeta() async {
    final nombre = nombreController.text.trim();
    final numero = numeroController.text.replaceAll(' ', '');
    final titular = titularController.text.trim();

    if (nombre.isEmpty ||
        titular.isEmpty ||
        !RegExp(r'^\d{16}$').hasMatch(numero)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa los datos correctamente.')),
      );
      return;
    }

    setState(() => guardando = true);

    try {
      final usuario = FirebaseAuth.instance.currentUser;

      if (usuario == null) {
        throw Exception('No existe una sesión activa.');
      }

      final referencia = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid)
          .collection('tarjetas');

      final existentes = await referencia.get();

      if (existentes.docs.length >= 5) {
        throw Exception('Máximo 5 tarjetas por usuario.');
      }

      // Tarjetas ficticias para el prototipo académico.
      // Cada tarjeta comienza con un saldo simulado de S/ 5,000.

      await referencia.add({
        'nombre': nombre,
        'ultimosDigitos': numero.substring(12),
        'titular': titular,
        'activa': true,
        'saldo': 5000.00,
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() => guardando = false);
      }
    }
  }

  @override
  void dispose() {
    nombreController.dispose();
    numeroController.dispose();
    titularController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar tarjeta'),
        backgroundColor: azulBCP,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vincula una tarjeta de demostración',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: azulBCP,
              ),
            ),
            const SizedBox(height: 25),

            TextField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre de tarjeta',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: numeroController,
              keyboardType: TextInputType.number,
              maxLength: 16,
              decoration: const InputDecoration(
                labelText: 'Número de tarjeta (16 dígitos)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: titularController,
              decoration: const InputDecoration(
                labelText: 'Nombre del titular',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: guardando ? null : guardarTarjeta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: azulBCP,
                  foregroundColor: Colors.white,
                ),
                child: guardando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('GUARDAR TARJETA'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
