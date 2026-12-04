import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Campo de texto con etiqueta, usado por el formulario de SKUs.
class CampoTexto extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final IconData? icono;
  final String? Function(String?)? validator;

  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.controller,
    this.hint = '',
    this.keyboardType = TextInputType.text,
    this.icono,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: icono == null
                ? null
                : Icon(icono, size: 16, color: AppColors.textMuted),
            hintText: hint,
            isDense: true,
          ),
        ),
      ],
    );
  }
}

/// Selector desplegable con etiqueta (categoría, tela, talla, color o motivo).
class CampoSelector extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final List<String> opciones;
  final ValueChanged<String> onChanged;

  const CampoSelector({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.bgInput,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderInput),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: valor,
              isExpanded: true,
              isDense: true,
              dropdownColor: AppColors.bgCardAlt,
              borderRadius: BorderRadius.circular(10),
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              items: opciones
                  .map((opcion) => DropdownMenuItem(value: opcion, child: Text(opcion)))
                  .toList(),
              onChanged: (seleccion) {
                if (seleccion != null) onChanged(seleccion);
              },
            ),
          ),
        ),
      ],
    );
  }
}
