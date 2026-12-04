import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppRouteItem {
  final String route;
  final String label;
  final String subtitle;
  final IconData icon;

  const AppRouteItem({
    required this.route,
    required this.label,
    required this.subtitle,
    required this.icon,
  });
}

class ProcessGroup {
  final String title;
  final IconData icon;
  final List<AppRouteItem> items;

  const ProcessGroup({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class AppShell extends StatelessWidget {
  final String currentRoute;
  final Widget child;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  const AppShell({
    super.key,
    required this.currentRoute,
    required this.child,
    required this.onNavigate,
    required this.onLogout,
  });

  static const List<ProcessGroup> processGroups = [
    ProcessGroup(
      title: 'Gestión & Control Gerencial',
      icon: Icons.dashboard_outlined,
      items: [
        AppRouteItem(
          route: '/dashboard',
          label: 'Dashboard Gerencial',
          subtitle: 'KPIs, ventas del día y stock',
          icon: Icons.dashboard_outlined,
        ),
        AppRouteItem(
          route: '/reportes',
          label: 'Analítica Ejecutiva',
          subtitle: 'Curva mensual y reportes',
          icon: Icons.bar_chart_rounded,
        ),
      ],
    ),
    ProcessGroup(
      title: 'Ventas y Pedidos',
      icon: Icons.shopping_bag_outlined,
      items: [
        AppRouteItem(
          route: '/ventas',
          label: 'Gestión de Ventas',
          subtitle: 'Detalle en fila, cobros y caja',
          icon: Icons.receipt_long_outlined,
        ),
        AppRouteItem(
          route: '/pedidos',
          label: 'Seguimiento de Pedidos',
          subtitle: 'Estado directo e historial',
          icon: Icons.local_shipping_outlined,
        ),
        AppRouteItem(
          route: '/devoluciones',
          label: 'Devoluciones y Garantías',
          subtitle: 'Logística inversa',
          icon: Icons.assignment_return_outlined,
        ),
      ],
    ),
    ProcessGroup(
      title: 'Inventario & Entradas',
      icon: Icons.inventory_2_outlined,
      items: [
        AppRouteItem(
          route: '/inventario',
          label: 'Inventario de SKUs',
          subtitle: 'Stock en tiempo real',
          icon: Icons.inventory_2_outlined,
        ),
        AppRouteItem(
          route: '/productos',
          label: 'Productos y Categorías',
          subtitle: 'Catálogo unificado y tallas',
          icon: Icons.checkroom_outlined,
        ),
        AppRouteItem(
          route: '/entradas',
          label: 'Entradas',
          subtitle: 'Recepción desde talleres',
          icon: Icons.factory_outlined,
        ),
        AppRouteItem(
          route: '/tallas',
          label: 'Gestión de Tallas',
          subtitle: 'Orden de medida y guía cm',
          icon: Icons.straighten_outlined,
        ),
        AppRouteItem(
          route: '/colores',
          label: 'Gestión de Colores',
          subtitle: 'Paleta HEX y stock por color',
          icon: Icons.palette_outlined,
        ),
      ],
    ),
    ProcessGroup(
      title: 'Relación con Clientes',
      icon: Icons.people_outline_rounded,
      items: [
        AppRouteItem(
          route: '/clientes',
          label: 'Clientes & CRM',
          subtitle: 'Directorio y contacto WhatsApp',
          icon: Icons.person_search_outlined,
        ),
      ],
    ),
    ProcessGroup(
      title: 'Gobierno & Seguridad',
      icon: Icons.admin_panel_settings_outlined,
      items: [
        AppRouteItem(
          route: '/usuarios',
          label: 'Usuarios del Sistema',
          subtitle: 'Control de accesos y estado',
          icon: Icons.manage_accounts_outlined,
        ),
        AppRouteItem(
          route: '/roles',
          label: 'Roles y Permisos (RBAC)',
          subtitle: 'Permisos detallados por modal',
          icon: Icons.verified_user_outlined,
        ),
        AppRouteItem(
          route: '/empleados',
          label: 'Empleados & Horarios',
          subtitle: 'Personal y turnos del equipo',
          icon: Icons.badge_outlined,
        ),
      ],
    ),
  ];

  int get _bottomNavIndex {
    if (currentRoute == '/dashboard') return 0;
    if (currentRoute == '/ventas' || currentRoute == '/pedidos' || currentRoute == '/devoluciones') {
      return 1;
    }
    if (currentRoute == '/inventario' || currentRoute == '/productos' || currentRoute == '/entradas') {
      return 2;
    }
    return 3;
  }

  void _openMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.45,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderInput,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Módulos por Proceso',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          onLogout();
                        },
                        icon: const Icon(Icons.logout_rounded, size: 16, color: AppColors.red),
                        label: const Text('Salir', style: TextStyle(color: AppColors.red, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(14),
                    itemCount: processGroups.length,
                    itemBuilder: (_, index) {
                      final group = processGroups[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bgCardAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ExpansionTile(
                          initiallyExpanded: group.items.any((i) => i.route == currentRoute),
                          iconColor: AppColors.emerald,
                          collapsedIconColor: AppColors.textMuted,
                          leading: Icon(group.icon, color: AppColors.emerald, size: 18),
                          title: Text(
                            group.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          children: group.items.map((item) {
                            final active = item.route == currentRoute;
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                item.icon,
                                size: 18,
                                color: active ? AppColors.emerald : AppColors.textMuted,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  color: active ? AppColors.emerald : AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                item.subtitle,
                                style: const TextStyle(color: AppColors.textDim, fontSize: 11),
                              ),
                              onTap: () {
                                Navigator.pop(ctx);
                                onNavigate(item.route);
                              },
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.bgHeader,
        titleSpacing: 16,
        title: const Text(
          'TRECE OS',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sin alertas nuevas por ahora')),
              );
            },
            icon: const Icon(Icons.notifications_none_rounded, size: 20, color: AppColors.textMuted),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 4),
            child: GestureDetector(
              onTap: () => _openMoreSheet(context),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.emerald.withValues(alpha: 0.45)),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'CM',
                  style: TextStyle(
                    color: AppColors.emerald,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borderSubtle),
        ),
      ),
      body: SafeArea(child: child),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgHeader,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: BottomNavigationBar(
          currentIndex: _bottomNavIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.bgHeader,
          selectedItemColor: AppColors.emerald,
          unselectedItemColor: AppColors.textDim,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          onTap: (idx) {
            if (idx == 0) onNavigate('/dashboard');
            if (idx == 1) onNavigate('/ventas');
            if (idx == 2) onNavigate('/inventario');
            if (idx == 3) _openMoreSheet(context);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart_rounded),
              label: 'Vender',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2_rounded),
              label: 'Inventario',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view_rounded),
              label: 'Más',
            ),
          ],
        ),
      ),
    );
  }
}
