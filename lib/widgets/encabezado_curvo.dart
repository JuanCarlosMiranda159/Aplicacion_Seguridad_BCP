import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class EncabezadoCurvo extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const EncabezadoCurvo({
    super.key,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: CurvaInferiorClipper(),
      child: Container(
        width: double.infinity,
        height: 190,
        color: azulBCP,
        child: Padding(
          padding: const EdgeInsets.only(top: 35, bottom: 45),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitulo,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurvaInferiorClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 35);

    path.quadraticBezierTo(
      size.width / 2,
      size.height - 75,
      size.width,
      size.height - 35,
    );
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
