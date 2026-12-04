import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/encabezado_curvo.dart';

class BloqueoHorarioScreen extends StatefulWidget {
  final String horarioActual;

  const BloqueoHorarioScreen({super.key, this.horarioActual = '23:00 - 06:00'});

  @override
  State<BloqueoHorarioScreen> createState() => _BloqueoHorarioScreenState();
}

class _BloqueoHorarioScreenState extends State<BloqueoHorarioScreen> {
  late TimeOfDay horaInicio;
  late TimeOfDay horaFin;

  @override
  void initState() {
    super.initState();

    final partes = widget.horarioActual.split(' - ');

    horaInicio = partes.length == 2
        ? convertirHora(partes[0])
        : const TimeOfDay(hour: 23, minute: 0);

    horaFin = partes.length == 2
        ? convertirHora(partes[1])
        : const TimeOfDay(hour: 6, minute: 0);
  }

  TimeOfDay convertirHora(String valor) {
    final partes = valor.split(':');

    if (partes.length != 2) {
      return const TimeOfDay(hour: 23, minute: 0);
    }

    return TimeOfDay(
      hour: int.tryParse(partes[0]) ?? 23,
      minute: int.tryParse(partes[1]) ?? 0,
    );
  }

  Future<void> seleccionarHora(bool esInicio) async {
    final horaSeleccionada = await showTimePicker(
      context: context,
      initialTime: esInicio ? horaInicio : horaFin,
    );

    if (horaSeleccionada != null) {
      setState(() {
        if (esInicio) {
          horaInicio = horaSeleccionada;
        } else {
          horaFin = horaSeleccionada;
        }
      });
    }
  }

  String formatoHora(TimeOfDay hora) {
    return '${hora.hour.toString().padLeft(2, '0')}:'
        '${hora.minute.toString().padLeft(2, '0')}';
  }

  void guardarHorario() {
    if (horaInicio.hour == horaFin.hour &&
        horaInicio.minute == horaFin.minute) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona horarios diferentes.')),
      );
      return;
    }

    final horario = '${formatoHora(horaInicio)} - ${formatoHora(horaFin)}';

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Bloqueo configurado: $horario')));

    Navigator.pop(context, horario);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const EncabezadoCurvo(
              titulo: 'Bloqueo horario',
              subtitulo: 'Controla cuándo se pueden realizar operaciones',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configura tu horario',
                      style: TextStyle(
                        color: azulBCP,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Selecciona el horario en el que deseas restringir '
                      'las operaciones con tu tarjeta. Esta configuración '
                      'busca ayudarte a prevenir movimientos no autorizados.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 35),
                    horarioItem(
                      titulo: 'Hora de inicio',
                      hora: formatoHora(horaInicio),
                      icono: Icons.lock_clock,
                      onTap: () => seleccionarHora(true),
                    ),
                    const SizedBox(height: 20),
                    horarioItem(
                      titulo: 'Hora de finalización',
                      hora: formatoHora(horaFin),
                      icono: Icons.lock_open,
                      onTap: () => seleccionarHora(false),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: azulBCP),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Durante el horario seleccionado, las '
                              'operaciones estarán restringidas en el '
                              'prototipo de J-BCP.',
                              style: TextStyle(
                                color: azulBCP,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: guardarHorario,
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

  Widget horarioItem({
    required String titulo,
    required String hora,
    required IconData icono,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icono, color: azulBCP, size: 30),
            const SizedBox(width: 15),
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
              hora,
              style: const TextStyle(
                color: azulBCP,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.edit, color: Colors.grey, size: 19),
          ],
        ),
      ),
    );
  }
}
