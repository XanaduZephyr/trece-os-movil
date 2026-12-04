import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Botón flotante de acento para registrar una nueva variante SKU.
/// Se reutiliza en las pantallas de Inventario y de Productos.
class BotonNuevoSku extends StatelessWidget {
  final VoidCallback onTap;
  final String texto;

  const BotonNuevoSku({super.key, required this.onTap, this.texto = 'Nuevo SKU'});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.emerald,
      elevation: 6,
      shadowColor: AppColors.emerald.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, size: 18, color: Colors.black),
              const SizedBox(width: 6),
              Text(
                texto,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
