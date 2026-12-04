# TRECE OS Móvil (Flutter / Dart)

Aplicación móvil administrativa para **TRECE BARRIO S.A.S.** (Medellín, Colombia), construida con **Flutter** y **Clean Architecture por Features**, siguiendo el flujo **Gitflow** para un equipo de 5 integrantes.

---

## Flujo de trabajo con Gitflow (Equipo de 5)

### Ramas principales
- `main`: Rama estable de producción (solo recibe merges desde `release/*` o `hotfix/*`). De aquí se compila el APK final.
- `develop`: Rama de integración continua donde se unen las funcionalidades de los 5 integrantes.

### Reparto de módulos y ramas `feature/*`

| Integrante | Rol / Módulo | Rama asignada | Carpeta de trabajo |
| :--- | :--- | :--- | :--- |
| **Líder (Creador del repo)** | Base, Navegación, Auth (Login) & Dashboard Gerencial | `develop` / `main` (base ya integrada) | `lib/core/`, `lib/shared/`, `lib/features/auth/`, `lib/features/dashboard/` |
| **Deimer** | Ventas (detalle en fila), Pedidos (estado directo) & Devoluciones | `feature/ventas-pedidos` | `lib/features/sales/`, `lib/features/orders/`, `lib/features/returns/` |
| **Esteban** | Inventario de SKUs, Productos y Categorías (1:N) | `feature/inventario-catalogo` | `lib/features/inventory/` |
| **Jose** | Entradas desde Talleres, Tallas (`cm`) & Colores (paleta HEX) | `feature/entradas-atributos` | `lib/features/entries/`, `lib/features/sizes/`, `lib/features/colors/` |
| **Jonathan** | Clientes (CRM), Usuarios, Roles (modal permisos), Empleados & Analítica | `feature/crm-gobierno` | `lib/features/crm/`, `lib/features/users/`, `lib/features/roles/`, `lib/features/employees/`, `lib/features/analytics/` |

---

## Comandos diarios para cada integrante

1. Clonar y ubicarse en `develop` actualizado:
   ```bash
   git clone https://github.com/XanaduZephyr/trece-os-movil.git
   cd trece-os-movil
   git checkout develop
   git pull origin develop
   flutter pub get
   ```

2. Crear su rama `feature/*` desde `develop` (según la tabla de arriba):
   ```bash
   # Ejemplo para Deimer:
   git checkout -b feature/ventas-pedidos
   ```

3. Trabajar **solo dentro de su carpeta asignada**, verificar que no haya errores y hacer commits:
   ```bash
   flutter analyze
   git add .
   git commit -m "feat: implementa pantalla de ..."
   git push -u origin feature/mi-modulo
   ```

4. Abrir un **Pull Request (PR)** en GitHub hacia la rama **`develop`** para que el líder lo revise y fusione.

---

## Compilar APK de prueba
```bash
flutter build apk --release
```
El archivo generado quedará en `build/app/outputs/flutter-apk/app-release.apk`.
