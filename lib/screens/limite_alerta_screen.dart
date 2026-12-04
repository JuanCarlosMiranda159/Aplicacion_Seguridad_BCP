import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/encabezado_curvo.dart';

class LimiteAlertaScreen extends StatefulWidget {
  final double limiteActual;

  const LimiteAlertaScreen({super.key, this.limiteActual = 500});

  @override
  State<LimiteAlertaScreen> createState() => _LimiteAlertaScreenState();
}

class _LimiteAlertaScreenState extends State<LimiteAlertaScreen> {
  late final TextEditingController montoController;

  @override
  void initState() {
    super.initState();
    montoController = TextEditingController(
      text: widget.limiteActual.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    montoController.dispose();
    super.dispose();
  }

  void guardarLimite() {
    final monto = double.tryParse(montoController.text);

    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa un monto válido.')));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Límite configurado: S/${monto.toStringAsFixed(2)}'),
      ),
    );

    Navigator.pop(context, monto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const EncabezadoCurvo(
              titulo: 'Límite de alerta',
              subtitulo: 'Personaliza el monto de tus operaciones',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configura tu límite',
                      style: TextStyle(
                        color: azulBCP,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Establece el monto de referencia para tus '
                      'operaciones. Cuando una operación supere '
                      'este valor, se solicitará una verificación adicional.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 35),
                    const Center(
                      child: Text(
                        'Monto establecido',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: montoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: azulBCP,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        prefixText: 'S/ ',
                        prefixStyle: const TextStyle(
                          color: azulBCP,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: guardarLimite,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: azulBCP,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'GUARDAR CONFIGURACIÓN',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
