import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../data/inventario_repository.dart';
import '../models/categoria.dart';
import '../models/disponibilidad_talla.dart';
import '../models/producto_catalogo.dart';
import '../models/producto_sku.dart';
import '../widgets/boton_nuevo_sku.dart';
import '../widgets/filtros.dart';
import '../widgets/producto_card.dart';
import '../widgets/sku_detalle_sheet.dart';
import '../widgets/sku_form_sheet.dart';

/// Pantalla de Productos: catálogo agrupado, categorías (1:N) y
/// disponibilidad por talla, sobre el estado compartido del inventario.
class ProductsPage extends StatefulWidget {
  /// Permite abrir la pantalla directamente en una pestaña
  /// (0 = Productos, 1 = Categorías, 2 = Tallas).
  final int pestanaInicial;

  const ProductsPage({super.key, this.pestanaInicial = 0});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final InventarioRepository _repo = InventarioRepository.instance;

  late int _pestana = widget.pestanaInicial.clamp(0, 2);
  String? _categoria;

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

  /// Abre el detalle de una variante desde la tarjeta del producto.
  Future<void> _abrirDetalle(ProductoSku sku) async {
    final nuevoStock = await mostrarDetalleSku(context, sku);
    if (!mounted || nuevoStock == null) return;
    _avisar('${sku.sku} actualizado · $nuevoStock und en bodega');
  }

  /// Registra una nueva variante SKU (con su categoría vinculada).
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
        final productos = _repo.agruparProductos(categoria: _categoria);

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                const Text(
                  'Productos',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_repo.totalProductos} productos · '
                  '${_repo.totalVariantes} variantes SKU · '
                  '${_repo.categorias.length} categorías',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 16),

                // KPIs del catálogo
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.42,
                  children: [
                    KpiCard(
                      title: 'Productos',
                      value: '${_repo.totalProductos}',
                      subtitle: 'agrupados por nombre',
                      icon: Icons.checkroom_outlined,
                      iconColor: AppColors.emerald,
                    ),
                    KpiCard(
                      title: 'Variantes SKU',
                      value: '${_repo.totalVariantes}',
                      subtitle: 'combinación talla + color',
                      icon: Icons.qr_code_2_rounded,
                      iconColor: AppColors.blue,
                      subtitleColor: AppColors.textMuted,
                    ),
                    KpiCard(
                      title: 'Stock total',
                      value: formatNumber(_repo.stockTotal),
                      subtitle: 'unidades disponibles',
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.emerald,
                    ),
                    KpiCard(
                      title: 'Categorías 1:N',
                      value: '${_repo.categorias.length}',
                      subtitle: '${_repo.bajoMinimo} variantes bajo mínimo',
                      icon: Icons.category_outlined,
                      iconColor: AppColors.amber,
                      subtitleColor: AppColors.amber,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _Pestanas(
                  valor: _pestana,
                  onChanged: (valor) => setState(() => _pestana = valor),
                ),
                const SizedBox(height: 14),

                ..._contenido(productos),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: BotonNuevoSku(
                texto: 'Registrar SKU',
                onTap: () => _abrirFormulario(),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Contenido de la pestaña activa (se apila dentro del [ListView]).
  List<Widget> _contenido(List<ProductoCatalogo> productos) {
    switch (_pestana) {
      case 1:
        return _categorias();
      case 2:
        return _tallas();
      default:
        return _productos(productos);
    }
  }

  /// Pestaña 1 · Productos agrupados por nombre + categoría.
  List<Widget> _productos(List<ProductoCatalogo> productos) {
    return [
      FiltroChips<String>(
        etiqueta: 'Categoría',
        opciones: _repo.nombresCategorias,
        seleccion: _categoria,
        textoDe: (categoria) => categoria,
        onChanged: (valor) => setState(() => _categoria = valor),
        textoTodos: 'Todas',
      ),
      const SizedBox(height: 12),
      if (productos.isEmpty)
        const _AvisoVacio(
          icono: Icons.search_off_rounded,
          titulo: 'Sin productos en esta categoría',
          mensaje: 'Cambia el filtro o registra una nueva variante SKU.',
        )
      else
        ...productos.map(
          (producto) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProductoCard(
              producto: producto,
              onVarianteTap: (sku) => _abrirDetalle(sku),
            ),
          ),
        ),
    ];
  }

  /// Pestaña 2 · Categorías con el conteo dinámico de su relación 1:N.
  List<Widget> _categorias() {
    return [
      const _Nota(
        icono: Icons.account_tree_outlined,
        texto: 'Relación 1:N · una categoría agrupa muchas variantes SKU. '
            'Los conteos se recalculan con cada ajuste o alta.',
      ),
      const SizedBox(height: 12),
      ..._repo.categorias.map(
        (categoria) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _CategoriaCard(
            categoria: categoria,
            variantes: _repo.variantesDeCategoria(categoria.nombre),
            stock: _repo.stockDeCategoria(categoria.nombre),
            onVerSkus: () => setState(() {
              _categoria = categoria.nombre;
              _pestana = 0;
            }),
          ),
        ),
      ),
    ];
  }

  /// Pestaña 3 · Disponibilidad consolidada por talla.
  List<Widget> _tallas() {
    final tallas = _repo.disponibilidadPorTalla;
    return [
      const _Nota(
        icono: Icons.straighten_outlined,
        texto: 'Existencias y alertas consolidadas por talla en todo el catálogo.',
      ),
      const SizedBox(height: 12),
      if (tallas.isEmpty)
        const _AvisoVacio(
          icono: Icons.straighten_outlined,
          titulo: 'Sin tallas registradas',
          mensaje: 'Registra una variante SKU para empezar a consolidar tallas.',
        )
      else
        ...tallas.map(
          (talla) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TallaCard(talla: talla),
          ),
        ),
    ];
  }
}

/// Selector de pestañas del catálogo (Productos · Categorías · Tallas).
class _Pestanas extends StatelessWidget {
  final int valor;
  final ValueChanged<int> onChanged;

  static const List<String> _titulos = ['Productos', 'Categorías', 'Tallas'];

  const _Pestanas({required this.valor, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(_titulos.length, (index) {
          final activo = index == valor;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: activo ? AppColors.emeraldSurface : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: activo
                        ? AppColors.emerald.withValues(alpha: 0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Text(
                  _titulos[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: activo ? AppColors.emerald : AppColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Nota contextual que explica el alcance de la pestaña activa.
class _Nota extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Nota({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.bgCardAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderInput),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado vacío reutilizable de las pestañas del catálogo.
class _AvisoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;

  const _AvisoVacio({
    required this.icono,
    required this.titulo,
    required this.mensaje,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icono, size: 30, color: AppColors.textDim),
          const SizedBox(height: 10),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Categoría del catálogo con el conteo dinámico de su relación 1:N.
class _CategoriaCard extends StatelessWidget {
  final Categoria categoria;
  final int variantes;
  final int stock;
  final VoidCallback onVerSkus;

  const _CategoriaCard({
    required this.categoria,
    required this.variantes,
    required this.stock,
    required this.onVerSkus,
  });

  @override
  Widget build(BuildContext context) {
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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.emerald.withValues(alpha: 0.28),
                  ),
                ),
                child: const Icon(
                  Icons.category_outlined,
                  size: 18,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoria.nombre,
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
                      categoria.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDim,
                        fontSize: 10.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: categoria.estado),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _DatoMetrica(titulo: 'Variantes 1:N', valor: '$variantes'),
              const SizedBox(width: 16),
              _DatoMetrica(titulo: 'Stock', valor: '${formatNumber(stock)} und'),
              const Spacer(),
              GestureDetector(
                onTap: onVerSkus,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgCardAlt,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderInput),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ver SKUs',
                        style: TextStyle(
                          color: AppColors.emerald,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 9,
                        color: AppColors.emerald,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Consolidado de una talla: variantes asignadas, stock y alertas.
class _TallaCard extends StatelessWidget {
  final DisponibilidadTalla talla;

  const _TallaCard({required this.talla});

  @override
  Widget build(BuildContext context) {
    final Color colorAlerta;
    final String textoAlerta;

    if (talla.sinAsignar) {
      colorAlerta = AppColors.textDim;
      textoAlerta = 'Sin SKUs';
    } else if (talla.alertas > 0) {
      colorAlerta = AppColors.amber;
      textoAlerta = '${talla.alertas} alertas';
    } else {
      colorAlerta = AppColors.emerald;
      textoAlerta = 'Sin alertas';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.bgCardAlt,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.borderInput),
            ),
            child: Text(
              talla.talla,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  talla.descripcion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${talla.variantes} variantes · '
                  '${formatNumber(talla.stock)} und en bodega',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            textoAlerta,
            style: TextStyle(
              color: colorAlerta,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Métrica corta usada en las tarjetas de categoría.
class _DatoMetrica extends StatelessWidget {
  final String titulo;
  final String valor;

  const _DatoMetrica({required this.titulo, required this.valor});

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
