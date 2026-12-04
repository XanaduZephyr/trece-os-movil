import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Buscador por SKU / producto / color usado en el inventario.
class BuscadorSkus extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  const BuscadorSkus({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint = 'Buscar por SKU, producto o color...',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 18,
          color: AppColors.textMuted,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
        hintText: hint,
      ),
    );
  }
}

/// Fila horizontal de chips de filtro rápido con opción "Todos".
class FiltroChips<T> extends StatelessWidget {
  final String etiqueta;
  final List<T> opciones;
  final T? seleccion;
  final String Function(T valor) textoDe;
  final ValueChanged<T?> onChanged;
  final String textoTodos;

  const FiltroChips({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.seleccion,
    required this.textoDe,
    required this.onChanged,
    this.textoTodos = 'Todos',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          etiqueta.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textDim,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ChipFiltro(
                texto: textoTodos,
                activo: seleccion == null,
                onTap: () => onChanged(null),
              ),
              ...opciones.map(
                (opcion) => Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _ChipFiltro(
                    texto: textoDe(opcion),
                    activo: seleccion == opcion,
                    onTap: () => onChanged(opcion),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.texto,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: activo ? AppColors.emeraldSurface : AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: activo
                ? AppColors.emerald.withValues(alpha: 0.45)
                : AppColors.borderInput,
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: activo ? AppColors.emerald : AppColors.textMuted,
            fontSize: 11.5,
            fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
