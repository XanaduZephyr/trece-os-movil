import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/inventario_repository.dart';
import '../models/producto_sku.dart';
import 'campos_formulario.dart';

/// Abre el formulario de registro / edición de una variante SKU.
/// Devuelve el SKU guardado o `null` si se cancela.
Future<ProductoSku?> mostrarFormularioSku(
  BuildContext context, {
  ProductoSku? sku,
}) {
  return showModalBottomSheet<ProductoSku>(
    context: context,
    backgroundColor: AppColors.bgCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _SkuFormSheet(sku: sku),
  );
}

class _SkuFormSheet extends StatefulWidget {
  final ProductoSku? sku;

  const _SkuFormSheet({this.sku});

  @override
  State<_SkuFormSheet> createState() => _SkuFormSheetState();
}

class _SkuFormSheetState extends State<_SkuFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final InventarioRepository _repo = InventarioRepository.instance;

  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _stock;
  late final TextEditingController _stockMin;
  late final TextEditingController _ubicacion;

  late String _categoria;
  late String _tela;
  late String _talla;
  late String _color;

  bool get _esEdicion => widget.sku != null;

  @override
  void initState() {
    super.initState();
    final sku = widget.sku;
    _nombre = TextEditingController(text: sku?.nombre ?? '');
    _precio = TextEditingController(text: sku == null ? '' : '${sku.precio}');
    _stock = TextEditingController(text: sku == null ? '' : '${sku.stock}');
    _stockMin = TextEditingController(text: sku == null ? '' : '${sku.stockMin}');
    _ubicacion = TextEditingController(text: sku?.ubicacion ?? '');

    _categoria = _conValorActual(_repo.nombresCategorias, sku?.categoria);
    _tela = _conValorActual(_repo.telasDisponibles, sku?.tela);
    _talla = _conValorActual(_repo.tallasDisponibles, sku?.talla);
    _color = _conValorActual(_repo.coloresDisponibles, sku?.color);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _stock.dispose();
    _stockMin.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  /// Garantiza que el valor actual exista dentro de las opciones del selector
  /// (evita el assert de [DropdownButton] al editar un SKU ya guardado).
  String _conValorActual(List<String> opciones, String? actual) {
    if (actual != null && !opciones.contains(actual)) {
      return opciones.isEmpty ? actual : opciones.first;
    }
    return actual ?? (opciones.isEmpty ? '' : opciones.first);
  }

  String? _validarObligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Campo obligatorio';
    return null;
  }

  String? _validarEntero(String? valor) {
    final numero = int.tryParse((valor ?? '').trim());
    if (numero == null) return 'Ingresa un número';
    if (numero < 0) return 'Debe ser positivo';
    return null;
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final nombre = _nombre.text.trim();
    final precio = int.parse(_precio.text.trim());
    final stock = int.parse(_stock.text.trim());
    final stockMin = int.parse(_stockMin.text.trim());
    final ubicacion = _ubicacion.text.trim();

    if (_esEdicion) {
      final actualizado = widget.sku!.copyWith(
        nombre: nombre,
        categoria: _categoria,
        tela: _tela,
        talla: _talla,
        color: _color,
        colorHex: _repo.hexDeColor(_color),
        precio: precio,
        stock: stock,
        stockMin: stockMin,
        ubicacion: ubicacion.isEmpty ? widget.sku!.ubicacion : ubicacion,
      );
      _repo.editarSku(actualizado);
      Navigator.of(context).pop(actualizado);
      return;
    }

    final creado = _repo.registrarSku(
      nombre: nombre,
      categoria: _categoria,
      tela: _tela,
      talla: _talla,
      color: _color,
      precio: precio,
      stock: stock,
      stockMin: stockMin,
      ubicacion: ubicacion.isEmpty ? 'Sin asignar' : ubicacion,
    );
    Navigator.of(context).pop(creado);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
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
                Text(
                  _esEdicion ? 'Editar variante SKU' : 'Nueva variante SKU',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _esEdicion
                      ? 'Actualiza los datos de ${widget.sku!.sku}'
                      : 'Registra producto, talla, color y categoría vinculada (1:N).',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 10.5),
                ),
                const SizedBox(height: 16),
                CampoTexto(
                  etiqueta: 'Nombre del producto',
                  controller: _nombre,
                  hint: 'Ej. Camiseta Oversize',
                  icono: Icons.checkroom_outlined,
                  validator: _validarObligatorio,
                ),
                const SizedBox(height: 12),
                CampoSelector(
                  etiqueta: 'Categoría vinculada',
                  valor: _categoria,
                  opciones: _repo.nombresCategorias,
                  onChanged: (valor) => setState(() => _categoria = valor),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CampoSelector(
                        etiqueta: 'Tela',
                        valor: _tela,
                        opciones: _repo.telasDisponibles,
                        onChanged: (valor) => setState(() => _tela = valor),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoSelector(
                        etiqueta: 'Talla',
                        valor: _talla,
                        opciones: _repo.tallasDisponibles,
                        onChanged: (valor) => setState(() => _talla = valor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CampoSelector(
                  etiqueta: 'Color',
                  valor: _color,
                  opciones: _repo.coloresDisponibles,
                  onChanged: (valor) => setState(() => _color = valor),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CampoTexto(
                        etiqueta: 'Precio (COP)',
                        controller: _precio,
                        hint: '120000',
                        keyboardType: TextInputType.number,
                        validator: _validarEntero,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoTexto(
                        etiqueta: 'Stock actual',
                        controller: _stock,
                        hint: '0',
                        keyboardType: TextInputType.number,
                        validator: _validarEntero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CampoTexto(
                        etiqueta: 'Stock mínimo',
                        controller: _stockMin,
                        hint: '15',
                        keyboardType: TextInputType.number,
                        validator: _validarEntero,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoTexto(
                        etiqueta: 'Ubicación',
                        controller: _ubicacion,
                        hint: 'Bodega central · B-02',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.borderInput),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _guardar,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: Text(
                          _esEdicion ? 'Guardar cambios' : 'Registrar SKU',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
