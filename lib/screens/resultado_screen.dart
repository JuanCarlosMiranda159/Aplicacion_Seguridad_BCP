import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ResultadoScreen extends StatelessWidget {
  final bool autorizada;
  final double montoOperacion;

  const ResultadoScreen({
    super.key,
    required this.autorizada,
    required this.montoOperacion,
  });

  @override
  Widget build(BuildContext context) {
    final Color colorEstado = autorizada ? Colors.green : Colors.red;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'J-BCP',
                style: TextStyle(
                  color: azulBCP,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 50),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: colorEstado.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  autorizada
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  color: colorEstado,
                  size: 85,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                autorizada ? '¡Operación autorizada!' : 'Operación rechazada',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorEstado,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                autorizada
                    ? 'La verificación se realizó correctamente. '
                          'La operación ha sido autorizada en el prototipo.'
                    : 'No se pudo completar la verificación. '
                          'La operación no fue autorizada en el prototipo.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 35),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FA),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Monto de la operación',
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'S/${montoOperacion.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: azulBCP,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulBCP,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'VOLVER AL INICIO',
                    style: TextStyle(fontWeight: FontWeight.bold),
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
