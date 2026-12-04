import 'package:flutter/material.dart';
import '../../features/analytics/pages/analytics_page.dart';
import '../../features/colors/pages/colors_page.dart';
import '../../features/crm/pages/crm_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/employees/pages/employees_page.dart';
import '../../features/entries/pages/entries_page.dart';
import '../../features/inventory/pages/inventory_page.dart';
import '../../features/inventory/pages/products_page.dart';
import '../../features/orders/pages/orders_page.dart';
import '../../features/returns/pages/returns_page.dart';
import '../../features/roles/pages/roles_page.dart';
import '../../features/sales/pages/sales_page.dart';
import '../../features/sizes/pages/sizes_page.dart';
import '../../features/users/pages/users_page.dart';

class AppRouter {
  AppRouter._();

  static Widget buildPage(String route) {
    switch (route) {
      case '/dashboard':
        return const DashboardPage();
      case '/reportes':
        return const AnalyticsPage();
      case '/ventas':
        return const SalesPage();
      case '/pedidos':
        return const OrdersPage();
      case '/devoluciones':
        return const ReturnsPage();
      case '/inventario':
        return const InventoryPage();
      case '/productos':
        return const ProductsPage();
      case '/categorias':
        return const ProductsPage(pestanaInicial: 1);
      case '/entradas':
        return const EntriesPage();
      case '/tallas':
        return const SizesPage();
      case '/colores':
        return const ColorsPage();
      case '/clientes':
        return const CrmPage();
      case '/usuarios':
        return const UsersPage();
      case '/roles':
        return const RolesPage();
      case '/empleados':
        return const EmployeesPage();
      default:
        return const DashboardPage();
    }
  }
}
