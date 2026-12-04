import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../data/inventario_repository.dart';
import '../models/producto_sku.dart';
import '../widgets/boton_nuevo_sku.dart';
import '../widgets/filtros.dart';
import '../widgets/sku_detalle_sheet.dart';
import '../widgets/sku_form_sheet.dart';
import '../widgets/sku_tile.dart';

/// Módulo "Inventario de SKUs" (rama feature/inventario-catalogo).
///
/// Lista de variantes con filtros por tela / estado, buscador por SKU y
/// acciones (Ver detalle, Ajustar stock, Editar) en modales bajo demanda:
/// no hay panel lateral fijo.
class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final InventarioRepository _repo = InventarioRepository.instance;
  final TextEditingController _buscador = TextEditingController();

  String _busqueda = '';
  String? _tela;
  EstadoStock? _estado;

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  bool get _hayFiltros =>
      _busqueda.isNotEmpty || _tela != null || _estado != null;

  void _limpiarFiltros() {
    _buscador.clear();
    setState(() {
      _busqueda = '';
      _tela = null;
      _estado = null;
    });
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: const TextStyle(fontSize: 12.5)),
        backgroundColor: AppColors.bgCardAlt,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Abre el detalle en modal; si se ajusta el stock, confirma el cambio.
  Future<void> _abrirDetalle(ProductoSku sku, {bool enfocarAjuste = false}) async {
    final nuevoStock = await mostrarDetalleSku(
      context,
      sku,
      enfocarAjuste: enfocarAjuste,
    );
    if (!mounted || nuevoStock == null) return;
    _avisar('${sku.sku} actualizado · $nuevoStock und en bodega');
  }

  /// Abre el formulario de registro (o edición) de variantes SKU.
  Future<void> _abrirFormulario({ProductoSku? sku}) async {
    final guardado = await mostrarFormularioSku(context, sku: sku);
    if (!mounted || guardado == null) return;
    _avisar(
      sku == null
          ? 'SKU ${guardado.sku} registrado en ${guardado.categoria}'
          : 'SKU ${guardado.sku} actualizado',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final resultados = _repo.filtrar(
          busqueda: _busqueda,
          tela: _tela,
          estado: _estado,
        );

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                const Text(
                  'Inventario',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_repo.totalVariantes} variantes · ${_repo.totalProductos} productos · '
                  '${formatNumber(_repo.stockTotal)} und en bodega',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 16),

                // KPIs operativos del inventario
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.42,
                  children: [
                    KpiCard(
                      title: 'Stock total',
                      value: formatNumber(_repo.stockTotal),
                      subtitle: 'unidades en bodega',
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.emerald,
                    ),
                    KpiCard(
                      title: 'Variantes SKU',
                      value: '${_repo.totalVariantes}',
                      subtitle: '${_repo.totalProductos} productos',
                      icon: Icons.qr_code_2_rounded,
                      iconColor: AppColors.blue,
                      subtitleColor: AppColors.textMuted,
                    ),
                    KpiCard(
                      title: 'Bajo mínimo',
                      value: '${_repo.bajoMinimo}',
                      subtitle: 'requieren reposición',
                      icon: Icons.trending_down_rounded,
                      iconColor: AppColors.amber,
                      subtitleColor: AppColors.amber,
                    ),
                    KpiCard(
                      title: 'Críticos',
                      value: '${_repo.criticos}',
                      subtitle: 'prioridad de compra',
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.red,
                      subtitleColor: AppColors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Buscador + filtros por tela y estado
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BuscadorSkus(
                        controller: _buscador,
                        onChanged: (valor) => setState(() => _busqueda = valor),
                      ),
                      const SizedBox(height: 12),
                      FiltroChips<String>(
                        etiqueta: 'Tela',
                        opciones: InventarioRepository.telasFiltro,
                        seleccion: _tela,
                        textoDe: (tela) => tela,
                        onChanged: (valor) => setState(() => _tela = valor),
                      ),
                      const SizedBox(height: 12),
                      FiltroChips<EstadoStock>(
                        etiqueta: 'Estado',
                        opciones: EstadoStock.values,
                        seleccion: _estado,
                        textoDe: (estado) => estado.etiqueta,
                        onChanged: (valor) => setState(() => _estado = valor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Encabezado de resultados
                Row(
                  children: [
                    Text(
                      '${resultados.length} de ${_repo.totalVariantes} variantes',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_hayFiltros)
                      GestureDetector(
                        onTap: _limpiarFiltros,
                        child: const Text(
                          'Limpiar filtros',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Lista de variantes SKU
                if (resultados.isEmpty)
                  const _InventarioVacio()
                else
                  ...resultados.map(
                    (sku) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SkuTile(
                        sku: sku,
                        onVerDetalle: () => _abrirDetalle(sku),
                        onAjustarStock: () =>
                            _abrirDetalle(sku, enfocarAjuste: true),
                        onEditar: () => _abrirFormulario(sku: sku),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: BotonNuevoSku(onTap: () => _abrirFormulario()),
            ),
          ],
        );
      },
    );
  }
}

/// Estado vacío cuando los filtros no encuentran variantes.
class _InventarioVacio extends StatelessWidget {
  const _InventarioVacio();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, size: 30, color: AppColors.textDim),
          SizedBox(height: 10),
          Text(
            'Sin variantes para estos filtros',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Ajusta la tela, el estado o el término de búsqueda.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

