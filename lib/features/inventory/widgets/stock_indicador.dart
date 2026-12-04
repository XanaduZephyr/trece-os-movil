import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/producto_sku.dart';

/// Color de acento asociado a cada estado de existencias.
Color colorDeEstado(EstadoStock estado) {
  switch (estado) {
    case EstadoStock.disponible:
      return AppColors.emerald;
    case EstadoStock.bajo:
      return AppColors.amber;
    case EstadoStock.critico:
      return AppColors.red;
  }
}

/// Superficie translúcida que acompaña al color de estado.
Color superficieDeEstado(EstadoStock estado) {
  switch (estado) {
    case EstadoStock.disponible:
      return AppColors.emeraldSurface;
    case EstadoStock.bajo:
      return AppColors.amberSurface;
    case EstadoStock.critico:
      return AppColors.redSurface;
  }
}

/// Barra de existencias con alerta de color: stock actual vs. mínimo.
class StockIndicador extends StatelessWidget {
  final int stock;
  final int stockMin;
  final bool compacto;

  const StockIndicador({
    super.key,
    required this.stock,
    required this.stockMin,
    this.compacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final estado = EstadoStock.calcular(stock, stockMin);
    final color = colorDeEstado(estado);
    final ratio = stockMin <= 0 ? 1.0 : (stock / stockMin).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$stock und',
                style: TextStyle(
                  color: color,
                  fontSize: compacto ? 11 : 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: ' / mín $stockMin',
                style: const TextStyle(
                  color: AppColors.textDim,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: compacto ? 4 : 6,
            color: AppColors.borderSubtle,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio,
              child: Container(color: color),
            ),
          ),
        ),
      ],
    );
  }
}

/// Insignia de estado de existencias ('Disponible', 'Bajo', 'Crítico').
class EstadoStockBadge extends StatelessWidget {
  final EstadoStock estado;

  const EstadoStockBadge({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: superficieDeEstado(estado),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
