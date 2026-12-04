import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/formatters.dart';
import '../models/producto_catalogo.dart';
import '../models/producto_sku.dart';
import 'sku_tile.dart';
import 'stock_indicador.dart';

/// Tarjeta de producto del catálogo: agrupa sus variantes talla/color
/// y expone el stock consolidado junto al rango de precios.
class ProductoCard extends StatelessWidget {
  final ProductoCatalogo producto;
  final ValueChanged<ProductoSku> onVarianteTap;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onVarianteTap,
  });

  @override
  Widget build(BuildContext context) {
    final precio = producto.precioDesde == producto.precioHasta
        ? formatCurrency(producto.precioDesde)
        : '${formatCurrency(producto.precioDesde)} – ${formatCurrency(producto.precioHasta)}';

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MiniaturaSku(imagen: producto.imagen, tamano: 56),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      producto.categoria,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDim,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        EstadoStockBadge(estado: producto.estadoConsolidado),
                        const SizedBox(width: 6),
                        Text(
                          '${producto.variantesTotal} variantes',
                          style: const TextStyle(
                            color: AppColors.textDim,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: producto.variantes
                .map((sku) => _ChipVariante(sku: sku, onTap: () => onVarianteTap(sku)))
                .toList(),
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _DatoMini(
                titulo: 'Stock total',
                valor: '${formatNumber(producto.stockTotal)} und',
              ),
              const SizedBox(width: 18),
              _DatoMini(titulo: 'Tela', valor: producto.tela),
              const Spacer(),
              Text(
                precio,
                style: const TextStyle(
                  color: AppColors.emerald,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Variante talla/color con su stock, coloreada según el estado.
class _ChipVariante extends StatelessWidget {
  final ProductoSku sku;
  final VoidCallback onTap;

  const _ChipVariante({required this.sku, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(sku.estado);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: superficieDeEstado(sku.estado),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.32)),
        ),
        child: Text(
          '${sku.talla} · ${sku.stock}',
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DatoMini extends StatelessWidget {
  final String titulo;
  final String valor;

  const _DatoMini({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: AppColors.textDim,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
