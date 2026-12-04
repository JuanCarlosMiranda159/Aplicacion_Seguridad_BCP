import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class VerificacionScreen extends StatefulWidget {
  const VerificacionScreen({super.key});

  @override
  State<VerificacionScreen> createState() => _VerificacionScreenState();
}

class _VerificacionScreenState extends State<VerificacionScreen> {
  final TextEditingController codigoController = TextEditingController();

  bool codigoIncorrecto = false;

  @override
  void dispose() {
    codigoController.dispose();
    super.dispose();
  }

  void verificarCodigo() {
    if (codigoController.text == '123456') {
      Navigator.pop(context, true);
    } else {
      setState(() {
        codigoIncorrecto = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 35),
              decoration: const BoxDecoration(
                color: azulBCP,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(35),
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: Colors.white,
                    size: 60,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'J-BCP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Verificación de seguridad',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    const Icon(
                      Icons.mark_email_read_outlined,
                      color: azulBCP,
                      size: 75,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Código de autorización',
                      style: TextStyle(
                        color: azulBCP,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Para continuar con tu operación, ingresa '
                      'el código de seguridad de 6 dígitos '
                      'enviado a tu correo registrado.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 35),

                    TextField(
                      controller: codigoController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: azulBCP,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 12,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '------',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          letterSpacing: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        errorText: codigoIncorrecto
                            ? 'Código incorrecto. Inténtalo nuevamente.'
                            : null,
                      ),
                      onChanged: (_) {
                        if (codigoIncorrecto) {
                          setState(() {
                            codigoIncorrecto = false;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Correo registrado: c******@gmail.com',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: verificarCodigo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: azulBCP,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'VERIFICAR CÓDIGO',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text(
                        'Cancelar operación',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Código de prueba: 123456',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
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
