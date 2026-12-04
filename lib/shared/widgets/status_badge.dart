import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();

    Color bg = AppColors.bgCardAlt;
    Color fg = AppColors.textMuted;
    Color border = AppColors.border;

    if (['activo', 'disponible', 'pagado', 'entregado', 'recibido', 'aprobada']
        .contains(normalized)) {
      bg = AppColors.emeraldSurface;
      fg = AppColors.emerald;
      border = AppColors.emerald.withValues(alpha: 0.35);
    } else if (['bajo', 'pendiente', 'parcial', 'en revisión', 'preparando']
        .contains(normalized)) {
      bg = AppColors.amberSurface;
      fg = AppColors.amber;
      border = AppColors.amber.withValues(alpha: 0.35);
    } else if (['en envío', 'en tránsito', 'por despachar'].contains(normalized)) {
      bg = AppColors.blueSurface;
      fg = AppColors.blue;
      border = AppColors.blue.withValues(alpha: 0.35);
    } else if (['crítico', 'inactivo', 'anulado', 'rechazada']
        .contains(normalized)) {
      bg = AppColors.redSurface;
      fg = AppColors.red;
      border = AppColors.red.withValues(alpha: 0.35);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
