// Dataset compartido para TRECE OS Móvil - TRECE BARRIO S.A.S.
// Sincronizado con los módulos web y los 16 mockups móviles.

class MockData {
  MockData._();

  static const List<Map<String, dynamic>> products = [
    {
      'id': 1,
      'sku': 'TB-TSH-240-BLK-S',
      'name': 'Camiseta Oversize',
      'tela': '240 GSM',
      'talla': 'S',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 24,
      'stockMin': 15,
      'estado': 'Disponible',
      'precio': 120000,
      'categoria': 'Camisetas Oversize',
      'imagen': 'assets/images/camiseta-oversize.png',
      'ubicacion': 'Bodega central · A-04',
    },
    {
      'id': 2,
      'sku': 'TB-TSH-240-BLK-M',
      'name': 'Camiseta Oversize',
      'tela': '240 GSM',
      'talla': 'M',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 18,
      'stockMin': 15,
      'estado': 'Disponible',
      'precio': 120000,
      'categoria': 'Camisetas Oversize',
      'imagen': 'assets/images/camiseta-oversize.png',
      'ubicacion': 'Bodega central · A-05',
    },
    {
      'id': 3,
      'sku': 'TB-TSH-240-BLK-L',
      'name': 'Camiseta Oversize',
      'tela': '240 GSM',
      'talla': 'L',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 10,
      'stockMin': 15,
      'estado': 'Bajo',
      'precio': 120000,
      'categoria': 'Camisetas Oversize',
      'imagen': 'assets/images/camiseta-oversize.png',
      'ubicacion': 'Bodega central · A-06',
    },
    {
      'id': 4,
      'sku': 'TB-TSH-400-WHT-XL',
      'name': 'Camiseta Heavy',
      'tela': '400 GSM',
      'talla': 'XL',
      'color': 'Blanco',
      'colorHex': 0xFFFFFFFF,
      'stock': 5,
      'stockMin': 15,
      'estado': 'Crítico',
      'precio': 160000,
      'categoria': 'Camisetas Oversize',
      'imagen': 'assets/images/camiseta-heavy.png',
      'ubicacion': 'Bodega central · B-01',
    },
    {
      'id': 5,
      'sku': 'TB-HOD-400-GRY-M',
      'name': 'Hoodie Essential',
      'tela': '400 GSM',
      'talla': 'M',
      'color': 'Gris',
      'colorHex': 0xFF8A8F92,
      'stock': 5,
      'stockMin': 15,
      'estado': 'Crítico',
      'precio': 280000,
      'categoria': 'Hoodies',
      'imagen': 'assets/images/hoodie-essential.png',
      'ubicacion': 'Bodega central · A-12',
    },
    {
      'id': 6,
      'sku': 'TB-HOD-400-BLK-L',
      'name': 'Hoodie Graphic',
      'tela': '400 GSM',
      'talla': 'L',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 7,
      'stockMin': 15,
      'estado': 'Bajo',
      'precio': 320000,
      'categoria': 'Hoodies',
      'imagen': 'assets/images/hoodie-400gsm.png',
      'ubicacion': 'Bodega central · A-14',
    },
    {
      'id': 7,
      'sku': 'TB-PAN-240-BLK-M',
      'name': 'Pantalón Cargo',
      'tela': '240 GSM',
      'talla': 'M',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 21,
      'stockMin': 20,
      'estado': 'Disponible',
      'precio': 260000,
      'categoria': 'Pantalones Cargo',
      'imagen': 'assets/images/pantalon-cargo.png',
      'ubicacion': 'Bodega central · C-02',
    },
    {
      'id': 8,
      'sku': 'TB-PAN-240-BLK-L',
      'name': 'Pantalón Cargo',
      'tela': '240 GSM',
      'talla': 'L',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 8,
      'stockMin': 20,
      'estado': 'Bajo',
      'precio': 260000,
      'categoria': 'Pantalones Cargo',
      'imagen': 'assets/images/pantalon-cargo.png',
      'ubicacion': 'Bodega central · C-03',
    },
    {
      'id': 9,
      'sku': 'TB-CAP-000-BLK-U',
      'name': 'Gorra Classic',
      'tela': '—',
      'talla': 'Única',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 25,
      'stockMin': 10,
      'estado': 'Disponible',
      'precio': 90000,
      'categoria': 'Accesorios',
      'imagen': 'assets/images/gorra-classic.png',
      'ubicacion': 'Bodega central · D-01',
    },
    {
      'id': 10,
      'sku': 'TB-BUZ-400-BLK-XL',
      'name': 'Buzo Zip',
      'tela': '400 GSM',
      'talla': 'XL',
      'color': 'Negro',
      'colorHex': 0xFF000000,
      'stock': 6,
      'stockMin': 15,
      'estado': 'Bajo',
      'precio': 300000,
      'categoria': 'Buzos y chaquetas',
      'imagen': 'assets/images/buzo-zip.png',
      'ubicacion': 'Bodega central · B-08',
    },
  ];

  static const List<Map<String, dynamic>> categories = [
    {'id': 1, 'nombre': 'Camisetas Oversize', 'descripcion': 'Camisetas de gran talla y fit urbano', 'productos': 24, 'estado': 'Activo'},
    {'id': 2, 'nombre': 'Hoodies', 'descripcion': 'Buzos con capota streetwear', 'productos': 18, 'estado': 'Activo'},
    {'id': 3, 'nombre': 'Pantalones Cargo', 'descripcion': 'Pantalones cargo y joggers', 'productos': 16, 'estado': 'Activo'},
    {'id': 4, 'nombre': 'Buzos y chaquetas', 'descripcion': 'Buzos con cremallera y chaquetas', 'productos': 9, 'estado': 'Activo'},
    {'id': 5, 'nombre': 'Accesorios', 'descripcion': 'Gorras, pasamontañas y balaclavas', 'productos': 6, 'estado': 'Activo'},
  ];

  static const List<Map<String, dynamic>> sizes = [
    {'id': 1, 'talla': 'S', 'descripcion': 'Pequeña', 'productos': 18, 'estado': 'Activo', 'orden': 1},
    {'id': 2, 'talla': 'M', 'descripcion': 'Mediana', 'productos': 42, 'estado': 'Activo', 'orden': 2},
    {'id': 3, 'talla': 'L', 'descripcion': 'Grande', 'productos': 36, 'estado': 'Activo', 'orden': 3},
    {'id': 4, 'talla': 'XL', 'descripcion': 'Extra grande', 'productos': 28, 'estado': 'Activo', 'orden': 4},
    {'id': 5, 'talla': 'Oversize', 'descripcion': 'Fit oversize', 'productos': 31, 'estado': 'Activo', 'orden': 5},
    {'id': 6, 'talla': 'Única', 'descripcion': 'Gorras y accesorios', 'productos': 12, 'estado': 'Activo', 'orden': 6},
  ];

  static const List<Map<String, dynamic>> sizeGuideCamisetas = [
    {'medida': 'Ancho de pecho', 's': 50, 'm': 53, 'l': 56, 'xl': 59, 'oversize': 62},
    {'medida': 'Largo total', 's': 70, 'm': 72, 'l': 74, 'xl': 76, 'oversize': 78},
    {'medida': 'Largo de manga', 's': 21, 'm': 22, 'l': 23, 'xl': 24, 'oversize': 26},
  ];

  static const List<Map<String, dynamic>> colors = [
    {'id': 1, 'nombre': 'Negro', 'hex': '#000000', 'colorInt': 0xFF000000, 'productos': 14, 'stock': 512, 'estado': 'Activo'},
    {'id': 2, 'nombre': 'Blanco', 'hex': '#FFFFFF', 'colorInt': 0xFFFFFFFF, 'productos': 10, 'stock': 348, 'estado': 'Activo'},
    {'id': 3, 'nombre': 'Gris', 'hex': '#6B7280', 'colorInt': 0xFF6B7280, 'productos': 6, 'stock': 176, 'estado': 'Activo'},
    {'id': 4, 'nombre': 'Beige', 'hex': '#D6C7B2', 'colorInt': 0xFFD6C7B2, 'productos': 4, 'stock': 94, 'estado': 'Activo'},
    {'id': 5, 'nombre': 'Verde Militar', 'hex': '#4D5D3B', 'colorInt': 0xFF4D5D3B, 'productos': 5, 'stock': 128, 'estado': 'Activo'},
    {'id': 6, 'nombre': 'Azul', 'hex': '#1E3A8A', 'colorInt': 0xFF1E3A8A, 'productos': 3, 'stock': 42, 'estado': 'Activo'},
    {'id': 7, 'nombre': 'Rojo', 'hex': '#991B1B', 'colorInt': 0xFF991B1B, 'productos': 2, 'stock': 0, 'estado': 'Inactivo'},
  ];

  static const List<Map<String, dynamic>> sales = [
    {'id': 1, 'nVenta': 'VT-2026-0148', 'fecha': '25/09/2026', 'cliente': 'Mateo Salazar', 'canal': 'POS', 'total': 520000, 'estadoPago': 'Pagado', 'estadoEnvio': 'Entregado'},
    {'id': 2, 'nVenta': 'VT-2026-0147', 'fecha': '25/09/2026', 'cliente': 'Valentina Rojas', 'canal': 'Web', 'total': 280000, 'estadoPago': 'Pendiente', 'estadoEnvio': 'En tránsito'},
    {'id': 3, 'nVenta': 'VT-2026-0146', 'fecha': '24/09/2026', 'cliente': 'Santiago Gómez', 'canal': 'WhatsApp', 'total': 1120000, 'estadoPago': 'Pagado', 'estadoEnvio': 'Preparando'},
    {'id': 4, 'nVenta': 'VT-2026-0145', 'fecha': '24/09/2026', 'cliente': 'Isabela Torres', 'canal': 'Web', 'total': 460000, 'estadoPago': 'Parcial', 'estadoEnvio': 'Por despachar'},
    {'id': 5, 'nVenta': 'VT-2026-0144', 'fecha': '23/09/2026', 'cliente': 'Juan Esteban', 'canal': 'POS', 'total': 380000, 'estadoPago': 'Pagado', 'estadoEnvio': 'Entregado'},
    {'id': 6, 'nVenta': 'VT-2026-0143', 'fecha': '23/09/2026', 'cliente': 'Camila Ríos', 'canal': 'Web', 'total': 195000, 'estadoPago': 'Anulado', 'estadoEnvio': '—'},
  ];

  static const List<Map<String, dynamic>> orders = [
    {'id': 1, 'idPedido': '#TRC-00124', 'cliente': 'Juan Pérez', 'canal': 'Web', 'items': 3, 'total': 672000, 'estado': 'Pendiente', 'fecha': '17 Sep 2026'},
    {'id': 2, 'idPedido': '#TRC-00123', 'cliente': 'María López', 'canal': 'Tienda', 'items': 1, 'total': 120000, 'estado': 'Pagado', 'fecha': '16 Sep 2026'},
    {'id': 3, 'idPedido': '#TRC-00122', 'cliente': 'Carlos Ramírez', 'canal': 'WhatsApp', 'items': 2, 'total': 540000, 'estado': 'En envío', 'fecha': '16 Sep 2026'},
    {'id': 4, 'idPedido': '#TRC-00121', 'cliente': 'Sofía Herrera', 'canal': 'Web', 'items': 1, 'total': 280000, 'estado': 'Entregado', 'fecha': '15 Sep 2026'},
    {'id': 5, 'idPedido': '#TRC-00120', 'cliente': 'Andrés Gómez', 'canal': 'Tienda', 'items': 4, 'total': 890000, 'estado': 'Pagado', 'fecha': '15 Sep 2026'},
  ];

  static const List<Map<String, dynamic>> returns = [
    {'id': 1, 'idDev': '#DEV-0018', 'idVenta': '#TRC-00121', 'cliente': 'Sofía Herrera', 'producto': 'Hoodie Essential', 'motivo': 'Talla incorrecta', 'estado': 'En revisión'},
    {'id': 2, 'idDev': '#DEV-0017', 'idVenta': '#TRC-00119', 'cliente': 'Laura Torres', 'producto': 'Camiseta Oversize', 'motivo': 'Defecto de fábrica', 'estado': 'Pendiente'},
    {'id': 3, 'idDev': '#DEV-0016', 'idVenta': '#TRC-00118', 'cliente': 'Diego Morales', 'producto': 'Pantalón Cargo', 'motivo': 'No le quedó', 'estado': 'Aprobada'},
    {'id': 4, 'idDev': '#DEV-0015', 'idVenta': '#TRC-00114', 'cliente': 'Mateo Rojas', 'producto': 'Gorra Classic', 'motivo': 'Producto dañado', 'estado': 'Rechazada'},
  ];

  static const List<Map<String, dynamic>> entries = [
    {'id': 1, 'lote': 'LT-2026-001', 'taller': 'Taller Aranjuez', 'unidades': 50, 'costoTotal': 900000, 'estado': 'Recibido', 'fecha': '24/09/2026'},
    {'id': 2, 'lote': 'LT-2026-002', 'taller': 'Taller Castilla', 'unidades': 30, 'costoTotal': 1350000, 'estado': 'Recibido', 'fecha': '22/09/2026'},
    {'id': 3, 'lote': 'LT-2026-003', 'taller': 'Taller Robledo', 'unidades': 40, 'costoTotal': 1520000, 'estado': 'Recibido', 'fecha': '20/09/2026'},
    {'id': 4, 'lote': 'LT-2026-004', 'taller': 'Taller Aranjuez', 'unidades': 60, 'costoTotal': 1500000, 'estado': 'Pendiente', 'fecha': '18/09/2026'},
    {'id': 5, 'lote': 'LT-2026-005', 'taller': 'Taller Manrique', 'unidades': 25, 'costoTotal': 625000, 'estado': 'Recibido', 'fecha': '15/09/2026'},
    {'id': 6, 'lote': 'LT-2026-006', 'taller': 'Taller Castilla', 'unidades': 18, 'costoTotal': 468000, 'estado': 'Anulado', 'fecha': '12/09/2026'},
  ];

  static const List<Map<String, dynamic>> customers = [
    {'id': 1, 'iniciales': 'MS', 'nombre': 'Mateo Salazar', 'email': 'mateo.salazar@gmail.com', 'telefono': '312 345 6789', 'ciudad': 'Medellín, Ant.', 'pedidos': 8, 'totalCompras': 520000, 'estado': 'Activo'},
    {'id': 2, 'iniciales': 'VR', 'nombre': 'Valentina Rojas', 'email': 'v.rojas@gmail.com', 'telefono': '300 112 3344', 'ciudad': 'Bogotá D.C.', 'pedidos': 4, 'totalCompras': 280000, 'estado': 'Activo'},
    {'id': 3, 'iniciales': 'SG', 'nombre': 'Santiago Gómez', 'email': 'santiago.g@gmail.com', 'telefono': '311 556 7788', 'ciudad': 'Envigado, Ant.', 'pedidos': 14, 'totalCompras': 1120000, 'estado': 'Activo'},
    {'id': 4, 'iniciales': 'IT', 'nombre': 'Isabela Torres', 'email': 'isa.torres@gmail.com', 'telefono': '320 998 7766', 'ciudad': 'Bello, Ant.', 'pedidos': 6, 'totalCompras': 460000, 'estado': 'Activo'},
  ];

  static const List<Map<String, dynamic>> users = [
    {'id': 1, 'iniciales': 'JB', 'nombre': 'Juan Betancourt', 'email': 'juan@trecebarrio.com', 'rol': 'Administrador', 'estado': 'Activo', 'ultimoAcceso': 'Hoy 10:24'},
    {'id': 2, 'iniciales': 'ML', 'nombre': 'María López', 'email': 'maria@trecebarrio.com', 'rol': 'Asistente de Ventas', 'estado': 'Activo', 'ultimoAcceso': 'Ayer 18:02'},
    {'id': 3, 'iniciales': 'CR', 'nombre': 'Carlos Ramírez', 'email': 'carlos@trecebarrio.com', 'rol': 'Jefe de Taller', 'estado': 'Activo', 'ultimoAcceso': '23/09/2026'},
    {'id': 4, 'iniciales': 'DM', 'nombre': 'Daniel Muñoz', 'email': 'daniel@trecebarrio.com', 'rol': 'Domiciliario', 'estado': 'Inactivo', 'ultimoAcceso': '10/09/2026'},
    {'id': 5, 'iniciales': 'VA', 'nombre': 'Valentina Arango', 'email': 'valentina@trecebarrio.com', 'rol': 'Asistente de Ventas', 'estado': 'Activo', 'ultimoAcceso': 'Hoy 09:11'},
  ];

  static const List<Map<String, dynamic>> roles = [
    {'id': 1, 'nombre': 'Administrador', 'descripcion': 'Acceso total al sistema', 'usuarios': 1, 'estado': 'Activo'},
    {'id': 2, 'nombre': 'Jefe de Taller', 'descripcion': 'Entradas e inventario', 'usuarios': 1, 'estado': 'Activo'},
    {'id': 3, 'nombre': 'Asistente de Ventas', 'descripcion': 'Ventas y atención al cliente', 'usuarios': 2, 'estado': 'Activo'},
    {'id': 4, 'nombre': 'Domiciliario', 'descripcion': 'Gestión de entregas', 'usuarios': 1, 'estado': 'Activo'},
  ];

  static const List<Map<String, dynamic>> employees = [
    {'id': 1, 'iniciales': 'AT', 'nombre': 'Andrés Toro', 'cargo': 'Director', 'telefono': '310 450 1122', 'novedad': 'Reintegro', 'estado': 'Activo'},
    {'id': 2, 'iniciales': 'LP', 'nombre': 'Laura Pérez', 'cargo': 'Diseño', 'telefono': '312 889 4411', 'novedad': 'Sin novedad', 'estado': 'Activo'},
    {'id': 3, 'iniciales': 'SR', 'nombre': 'Sebastián Ruiz', 'cargo': 'Corte y confección', 'telefono': '315 220 9933', 'novedad': 'Sin novedad', 'estado': 'Activo'},
    {'id': 4, 'iniciales': 'CG', 'nombre': 'Camila García', 'cargo': 'Ventas', 'telefono': '301 774 5566', 'novedad': 'Sin novedad', 'estado': 'Activo'},
    {'id': 5, 'iniciales': 'FD', 'nombre': 'Felipe Díaz', 'cargo': 'Bodega', 'telefono': '304 992 1100', 'novedad': 'Sin novedad', 'estado': 'Activo'},
  ];
}
