import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/formatters.dart';
import '../data/inventario_repository.dart';
import '../models/producto_sku.dart';
import 'campos_formulario.dart';
import 'sku_form_sheet.dart';
import 'sku_tile.dart';
import 'stock_indicador.dart';

/// Abre el detalle completo del SKU en un modal bajo demanda.
/// Devuelve el nuevo stock cuando se guarda un ajuste, o `null` si se cierra.
Future<int?> mostrarDetalleSku(
  BuildContext context,
  ProductoSku sku, {
  bool enfocarAjuste = false,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: AppColors.bgCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _SkuDetalleSheet(skuId: sku.id, enfocarAjuste: enfocarAjuste),
  );
}

class _SkuDetalleSheet extends StatefulWidget {
  final int skuId;
  final bool enfocarAjuste;

  const _SkuDetalleSheet({required this.skuId, required this.enfocarAjuste});

  @override
  State<_SkuDetalleSheet> createState() => _SkuDetalleSheetState();
}

class _SkuDetalleSheetState extends State<_SkuDetalleSheet> {
  final InventarioRepository _repo = InventarioRepository.instance;
  late int _valorAjuste;
  String _motivo = InventarioRepository.motivosAjuste.first;

  @override
  void initState() {
    super.initState();
    _valorAjuste = _repo.buscarPorId(widget.skuId)?.stock ?? 0;
  }

  void _cambiarValor(int delta) {
    final nuevo = _valorAjuste + delta;
    setState(() => _valorAjuste = nuevo < 0 ? 0 : nuevo);
  }

  void _aplicarAjuste() {
    _repo.ajustarStock(widget.skuId, _valorAjuste);
    Navigator.of(context).pop(_valorAjuste);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final sku = _repo.buscarPorId(widget.skuId);
        if (sku == null) return const SizedBox.shrink();

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderInput,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sku.nombre,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              sku.sku,
                              style: const TextStyle(
                                color: AppColors.textDim,
                                fontSize: 11,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      EstadoStockBadge(estado: sku.estado),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MiniaturaSku(imagen: sku.imagen, tamano: 92),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Dato(titulo: 'Categoría', valor: sku.categoria),
                            const SizedBox(height: 10),
                            _Dato(titulo: 'Tela', valor: sku.tela),
                            const SizedBox(height: 10),
                            _Dato(titulo: 'Talla', valor: sku.talla),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Dato(
                          titulo: 'Color',
                          valor: sku.color,
                          colorPunto: Color(sku.colorHex),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Dato(
                          titulo: 'Precio',
                          valor: formatCurrency(sku.precio),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Dato(titulo: 'Ubicación', valor: sku.ubicacion),
                  const SizedBox(height: 16),
                  _BloqueExistencias(sku: sku, resaltado: widget.enfocarAjuste),
                  const SizedBox(height: 16),
                  _BloqueAjuste(
                    valor: _valorAjuste,
                    motivo: _motivo,
                    onMenos: () => _cambiarValor(-1),
                    onMas: () => _cambiarValor(1),
                    onDelta: _cambiarValor,
                    onMotivo: (valor) => setState(() => _motivo = valor),
                    onEditar: () => mostrarFormularioSku(context, sku: sku),
                    onGuardar: _aplicarAjuste,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Dato extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color? colorPunto;

  const _Dato({required this.titulo, required this.valor, this.colorPunto});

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
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            if (colorPunto != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: colorPunto,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                valor,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BloqueExistencias extends StatelessWidget {
  final ProductoSku sku;
  final bool resaltado;

  const _BloqueExistencias({required this.sku, required this.resaltado});

  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(sku.estado);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: resaltado ? AppColors.emerald.withValues(alpha: 0.45) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Existencias',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'Mínimo ${sku.stockMin} und',
                style: const TextStyle(color: AppColors.textDim, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${sku.stock}',
                style: TextStyle(
                  color: color,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 4, left: 3),
                child: Text(
                  'und',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
              const Spacer(),
              Text(
                'Cobertura ${(sku.cobertura * 100).round()}%',
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 6,
              color: AppColors.borderSubtle,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: sku.cobertura,
                child: Container(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BloqueAjuste extends StatelessWidget {
  final int valor;
  final String motivo;
  final VoidCallback onMenos;
  final VoidCallback onMas;
  final ValueChanged<int> onDelta;
  final ValueChanged<String> onMotivo;
  final VoidCallback onEditar;
  final VoidCallback onGuardar;

  const _BloqueAjuste({
    required this.valor,
    required this.motivo,
    required this.onMenos,
    required this.onMas,
    required this.onDelta,
    required this.onMotivo,
    required this.onEditar,
    required this.onGuardar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Ajustar existencias',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'El estado se recalcula automáticamente contra el stock mínimo.',
          style: TextStyle(color: AppColors.textDim, fontSize: 10.5),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _BotonPaso(icono: Icons.remove_rounded, onTap: onMenos),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bgInput,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderInput),
                ),
                child: Text(
                  '$valor',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _BotonPaso(icono: Icons.add_rounded, onTap: onMas),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ChipDelta(texto: '−5', onTap: () => onDelta(-5)),
            _ChipDelta(texto: '−10', onTap: () => onDelta(-10)),
            _ChipDelta(texto: '+5', onTap: () => onDelta(5)),
            _ChipDelta(texto: '+10', onTap: () => onDelta(10)),
            _ChipDelta(texto: '+25', onTap: () => onDelta(25)),
          ],
        ),
        const SizedBox(height: 12),
        CampoSelector(
          etiqueta: 'Motivo del ajuste',
          valor: motivo,
          opciones: InventarioRepository.motivosAjuste,
          onChanged: onMotivo,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onEditar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.borderInput),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text(
                  'Editar SKU',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onGuardar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.save_outlined, size: 15),
                label: const Text(
                  'Guardar',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BotonPaso extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;

  const _BotonPaso({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderInput),
        ),
        child: Icon(icono, size: 18, color: AppColors.textSecondary),
      ),
    );
  }
}

class _ChipDelta extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;

  const _ChipDelta({required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderInput),
        ),
        child: Text(
          texto,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}


