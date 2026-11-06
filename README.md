# Sistema de Inventario — UPN (`WebApiUpnInventario`)

API REST desarrollada en **ASP.NET Core (.NET 8, C#)** con base de datos **SQL Server 2022** y procedimientos almacenados (`Stored Procedures`), diseñada como servicio Backend para la aplicación móvil/web de gestión de inventario en Flutter.

---

## Características Principales

* **Autenticación de Usuarios (`/api/Logueo`):** Validación de usuario y contraseña mediante `usp_logueo_usuario`.
* **Catálogos Maestros (`/api/Combos`):** Endpoints para listar Tipos de Movimiento (`ING`/`SAL`), Unidades de Medida, Áreas y Usuarios activos.
* **Gestión de Productos (`/api/Producto`):** Consulta del catálogo de productos con su stock actual (`usp_listar_producto`) y registro de nuevos productos con autogeneración de código correlativo (`PRO0000001`).
* **Movimientos de Inventario (`/api/Inventario`):**
  * Registro de entradas (`ING`) y salidas (`SAL`) con actualización automática del stock en `dbo.Producto` y validación de saldo disponible (`usp_insertar_inventario`).
  * Consulta general de movimientos y filtrado por **Producto** (`usp_listar_inventario_x_producto`) o por **Usuario** (`usp_listar_inventario_x_usuario`).
* **Inicialización Automática de Base de Datos (`db-init`):** Al levantar el entorno con Docker, se crea automáticamente la base de datos `BD_INVENTARIO_UPN`, sus 6 tablas, 11 procedimientos almacenados y datos semilla reales.

---

## Stack Tecnológico

* **Backend Framework:** [ASP.NET Core Web API](https://learn.microsoft.com/en-us/aspnet/core/) (**.NET 8.0**, C#)
* **Base de Datos:** **Microsoft SQL Server 2022** (`mcr.microsoft.com/mssql/server:2022-latest`)
* **Acceso a Datos:** ADO.NET con [`Microsoft.Data.SqlClient`](https://www.nuget.org/packages/Microsoft.Data.SqlClient) (`5.2.2`) y *Stored Procedures*
* **Documentación Interactiva:** **Swagger / OpenAPI** (`Swashbuckle.AspNetCore` `6.6.2`)
* **Entorno de Desarrollo:** Docker Compose & VS Code Dev Containers (`.devcontainer`)

---

## Estructura del Proyecto

```text
UPN-INVENTARIO2-BACKEND/
├── .devcontainer/
│   ├── Dockerfile                      # Imagen Debian 13 + .NET 8 SDK + Zsh + Starship
│   ├── devcontainer.json               # Configuración de VS Code Dev Containers (UID sync, extensiones C#/SQL)
│   └── docker-compose.yml              # Servicios: app (.NET 8), db (SQL Server 2022) y db-init (auto-seed)
├── .vscode/
│   └── settings.json                   # Conexión preconfigurada a SQL Server para la extensión mssql
├── database/
│   └── 01_schema_and_seed.sql          # Creación de BD_INVENTARIO_UPN, 6 tablas, 11 SPs y datos semilla
├── docs/
│   ├── DEVELOPMENT.md                  # Guía detallada de instalación, Docker, WSL y troubleshooting
│   └── INFRASTRUCTURE.md               # Arquitectura en Azure, red interna VNet, servicios y costos
├── WebApiUpnInventario/
│   ├── Controllers/
│   │   ├── CombosController.cs         # GET /api/Combos/ListarTipo, ListarUnidad, ListarArea, ListarUsuario
│   │   ├── InventarioController.cs     # PUT /InsertarInventario, GET /ListarInventario, xProducto, xUsuario
│   │   ├── LogueoController.cs         # GET /api/Logueo/LogueoUsuario/{codUsuario}/{dscClave}
│   │   └── ProductoController.cs       # GET /api/Producto/ListarProducto, PUT /InsertarProducto
│   ├── Models/
│   │   ├── Combos.cs                   # Modelos de catálogos (Tipo, Unidad, Area, UsuarioCombo)
│   │   ├── Inventario.cs               # Modelos de movimientos e inserción de inventario
│   │   ├── Producto.cs                 # Modelos de producto y petición de registro
│   │   └── Usuario.cs                  # Modelo de usuario autenticado
│   ├── Program.cs                      # Configuración de Swagger, CORS y controladores
│   ├── WebApiUpnInventario.csproj      # Definición del proyecto .NET 8 y dependencias NuGet
│   └── appsettings.json                # Cadena de conexión local (CadenaSQL)
└── Makefile                            # Atajos: make dev, make restore, make build, make clean, make db-init
```

---

## Inicio Rápido (Quick Start)

### Opción 1: Desde VS Code con Dev Containers
1. Abre el proyecto en **Visual Studio Code**.
2. Presiona `F1` y ejecuta **`Dev Containers: Reopen in Container`**.
3. En la terminal integrada del contenedor, levanta el servidor de desarrollo:
   ```bash
   make dev
   ```
4. Abre **[http://localhost:5000/swagger](http://localhost:5000/swagger)** en tu navegador.

### Opción 2: Desde terminal WSL (Modo ligero sin abrir VS Code en contenedor)
```bash
cd ~/sites/cloud/UPN-INVENTARIO2-BACKEND
docker compose -f .devcontainer/docker-compose.yml up -d
make dev
```

### Comandos disponibles (`Makefile`)

| Comando | Descripción | Equivalente .NET / SQL |
| :--- | :--- | :--- |
| `make dev` | Levanta la API con *Hot Reload* en `0.0.0.0:5000` | `dotnet watch run --project WebApiUpnInventario --urls http://0.0.0.0:5000` |
| `make restore` | Descarga las dependencias NuGet | `dotnet restore WebApiUpnInventario` |
| `make build` | Compila el proyecto .NET 8 | `dotnet build WebApiUpnInventario` |
| `make clean` | Limpia la caché de compilación | `dotnet clean WebApiUpnInventario` |
| `make db-init` | Re-ejecuta el script SQL de tablas, SPs y datos semilla | `sqlcmd -i /database/01_schema_and_seed.sql` |

---

## Credenciales de Prueba (Seed Data)

* **Usuarios de la aplicación (`dbo.Usuario`):**
  * **Usuarios:** `BGALVAN`, `AVEGA`, `KDELACRUZ`, `MNECIOSUP`, `WCRUZ` o `EHUAYLLA`
  * **Contraseña:** `123456`
* **Conexión a SQL Server (`localhost,1433` o `db,1433`):**
  * **Base de datos:** `BD_INVENTARIO_UPN`
  * **Usuario:** `sa`
  * **Contraseña:** `UpnInventario2026!`

📖 **Documentación Técnica Adicional:**
* **[Guía de Desarrollo y Docker (`docs/DEVELOPMENT.md`)](./docs/DEVELOPMENT.md):** Requisitos previos, exploración de tablas SQL Server con un clic, mapeo de volúmenes y solución de problemas.
* **[Arquitectura de Infraestructura en Azure (`docs/INFRASTRUCTURE.md`)](./docs/INFRASTRUCTURE.md):** Diagrama PaaS + Red Interna (`VNet`), catálogo de servicios en Azure, análisis de costos/facturación y guía de despliegue.
* **[Guía de Contribución y Releases (`CONTRIBUTING.md`)](./CONTRIBUTING.md):** Flujo de ramas GitFlow, despliegue con Tags `*.*.*`, manejo de secretos y estilo de commits.
* **[Historial de Cambios (`CHANGELOG.md`)](./CHANGELOG.md):** Registro formal de versiones y cambios del proyecto bajo *Keep a Changelog*.
