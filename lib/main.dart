import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/pages/login_page.dart';
import 'shared/widgets/app_shell.dart';

void main() {
  runApp(const TreceOsApp());
}

class TreceOsApp extends StatefulWidget {
  const TreceOsApp({super.key});

  @override
  State<TreceOsApp> createState() => _TreceOsAppState();
}

class _TreceOsAppState extends State<TreceOsApp> {
  bool _isAuthenticated = false;
  String _currentRoute = '/dashboard';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TRECE OS Móvil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: _isAuthenticated
          ? AppShell(
              currentRoute: _currentRoute,
              onNavigate: (route) => setState(() => _currentRoute = route),
              onLogout: () => setState(() {
                _isAuthenticated = false;
                _currentRoute = '/dashboard';
              }),
              child: AppRouter.buildPage(_currentRoute),
            )
          : LoginPage(
              onLoginSuccess: () => setState(() => _isAuthenticated = true),
            ),
    );
  }
}
