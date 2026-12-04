import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/producto_sku.dart';
import 'stock_indicador.dart';

/// Fila de una variante SKU dentro del inventario.
/// Muestra miniatura, talla, stock con color de alerta y acciones
/// (Ver detalle, Ajustar stock, Editar).
class SkuTile extends StatelessWidget {
  final ProductoSku sku;
  final VoidCallback onVerDetalle;
  final VoidCallback onAjustarStock;
  final VoidCallback onEditar;

  const SkuTile({
    super.key,
    required this.sku,
    required this.onVerDetalle,
    required this.onAjustarStock,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(sku.estado);

    return Container(
      padding: const EdgeInsets.all(12),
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
              MiniaturaSku(imagen: sku.imagen, tamano: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sku.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      sku.sku,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDim,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${sku.stock}',
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Text(
                    'und',
                    style: TextStyle(color: AppColors.textDim, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Etiqueta(icono: Icons.layers_outlined, texto: sku.tela),
              _Etiqueta(icono: Icons.straighten_outlined, texto: 'Talla ${sku.talla}'),
              _Etiqueta(texto: sku.color, colorPunto: Color(sku.colorHex)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StockIndicador(
                  stock: sku.stock,
                  stockMin: sku.stockMin,
                  compacto: true,
                ),
              ),
              const SizedBox(width: 8),
              EstadoStockBadge(estado: sku.estado),
              _MenuAcciones(
                onVerDetalle: onVerDetalle,
                onAjustarStock: onAjustarStock,
                onEditar: onEditar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Miniatura de la foto del producto con respaldo cuando el asset no existe.
class MiniaturaSku extends StatelessWidget {
  final String imagen;
  final double tamano;

  const MiniaturaSku({super.key, required this.imagen, this.tamano = 46});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: tamano,
        height: tamano,
        color: AppColors.bgCardAlt,
        child: Image.asset(
          imagen,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.checkroom_outlined,
            size: tamano * 0.42,
            color: AppColors.textDim,
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final IconData? icono;
  final Color? colorPunto;

  const _Etiqueta({required this.texto, this.icono, this.colorPunto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgCardAlt,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.borderInput),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (colorPunto != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colorPunto,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
            ),
            const SizedBox(width: 5),
          ],
          if (icono != null) ...[
            Icon(icono, size: 10, color: AppColors.textDim),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuAcciones extends StatelessWidget {
  final VoidCallback onVerDetalle;
  final VoidCallback onAjustarStock;
  final VoidCallback onEditar;

  const _MenuAcciones({
    required this.onVerDetalle,
    required this.onAjustarStock,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: 'Acciones del SKU',
      color: AppColors.bgCardAlt,
      icon: const Icon(
        Icons.more_vert_rounded,
        size: 18,
        color: AppColors.textMuted,
      ),
      onSelected: (opcion) {
        if (opcion == 'detalle') onVerDetalle();
        if (opcion == 'ajustar') onAjustarStock();
        if (opcion == 'editar') onEditar();
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'detalle',
          child: _OpcionMenu(icono: Icons.visibility_outlined, texto: 'Ver detalle'),
        ),
        PopupMenuItem(
          value: 'ajustar',
          child: _OpcionMenu(icono: Icons.tune_rounded, texto: 'Ajustar stock'),
        ),
        PopupMenuItem(
          value: 'editar',
          child: _OpcionMenu(icono: Icons.edit_outlined, texto: 'Editar'),
        ),
      ],
    );
  }
}

class _OpcionMenu extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _OpcionMenu({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Text(texto, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
      ],
    );
  }
}

