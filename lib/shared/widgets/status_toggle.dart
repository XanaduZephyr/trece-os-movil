import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Control deslizante ACTIVO / INACTIVO sincronizado con el diseño de TRECE OS.
class StatusToggle extends StatelessWidget {
  final bool isActive;
  final ValueChanged<bool> onChanged;
  final String activeLabel;
  final String inactiveLabel;

  const StatusToggle({
    super.key,
    required this.isActive,
    required this.onChanged,
    this.activeLabel = 'ACTIVO',
    this.inactiveLabel = 'INACTIVO',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isActive),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 26,
        width: 110,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0A1B13) : const Color(0xFF1F1114),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive
                ? AppColors.emerald.withValues(alpha: 0.45)
                : AppColors.red.withValues(alpha: 0.45),
          ),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: isActive ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 52,
                height: 20,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.emerald : AppColors.red,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      activeLabel,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: isActive ? Colors.black : AppColors.textDim,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      inactiveLabel,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: !isActive ? Colors.white : AppColors.textDim,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
