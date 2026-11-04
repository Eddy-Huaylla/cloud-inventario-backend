# Guía de Desarrollo y Entorno Docker (`.devcontainer`)

Esta guía detalla los requisitos técnicos, cómo levantar el entorno de desarrollo del Backend (**ASP.NET Core .NET 8 + SQL Server 2022**) en contenedores sin instalar Visual Studio ni SQL Server en tu máquina local, la conexión a la base de datos, gestión de volúmenes/permisos y la solución de problemas frecuentes.

---

## 1. Requisitos Previos

El proyecto cuenta con configuración de **Dev Containers (`.devcontainer`)** para aislar el SDK de **.NET 8** y el motor **SQL Server 2022** dentro de Docker.

### Opción A: Desarrollo con Docker / Dev Container (Recomendado)

Solo necesitas tener instalado en tu PC:

1. **[Docker Desktop](https://www.docker.com/products/docker-desktop/)**
   * En Windows: tener activado **WSL 2** y la integración con tu distribución en *Settings → Resources → WSL integration*.
2. **[Visual Studio Code](https://code.visualstudio.com/)** con las extensiones:
   * [**Dev Containers**](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) (`ms-vscode-remote.remote-containers`)
   * *(Opcional en Windows)* [**WSL**](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-wsl) (`ms-vscode-remote.remote-wsl`)
3. **Navegador Web** para abrir la documentación interactiva **Swagger UI** en `http://localhost:5000/swagger`.

---

### Opción B: Desarrollo Local (Sin Docker)

Si prefieres ejecutarlo de forma nativa en tu sistema operativo:

* **.NET 8.0 SDK** (`^8.0`)
* **SQL Server 2022** (Developer / Express) + **SQL Server Management Studio (SSMS)**
* **Visual Studio 2022** o **Visual Studio Code** con la extensión `ms-dotnettools.csharp`

---

## 2. Levantar el Proyecto

Tienes **dos formas** de levantar el entorno con Docker según la memoria RAM de tu equipo:

### Forma 1: Desde Visual Studio Code con Dev Containers

#### Paso 1: Clonar el repositorio y abrir en VS Code

```bash
git clone <URL_DEL_REPOSITORIO>
cd UPN-INVENTARIO2-BACKEND
code .
```

#### Paso 2: Reabrir en el Contenedor

1. En **VS Code**, presiona **`F1`** (o **`Ctrl + Shift + P`**).
2. Selecciona:
   ```text
   Dev Containers: Reopen in Container
   ```
3. **¿Qué configura automáticamente el contenedor?**
   * Levanta el contenedor **`upn-inventario2-backend-db`** con **SQL Server 2022** en el puerto `1433` (con límite optimizado de memoria `MSSQL_MEMORY_LIMIT_MB=800`).
   * Ejecuta el contenedor **`upn-inventario2-backend-db-init`**, que espera a que SQL Server esté saludable (*healthy*) y corre automáticamente el script [`database/01_schema_and_seed.sql`](../database/01_schema_and_seed.sql) creando la base de datos **`BD_INVENTARIO_UPN`**, las **6 tablas**, los **11 procedimientos almacenados (`usp_*`)** y los **datos semilla**.
   * Construye la imagen **`upn-inventario2-backend-app`** basada en `debian:13-slim` con el usuario `web`, terminal `zsh` + `starship` y el **.NET 8.0 SDK** preinstalado.
   * **Sincroniza automáticamente el `UID/GID` (`updateRemoteUserUID: true`)** para evitar conflictos de permisos en los archivos compartidos.
   * Instala las extensiones de C# (`ms-dotnettools.csharp`) y SQL Server (`ms-mssql.mssql`), dejando preconfigurada la conexión a la base de datos en [`.vscode/settings.json`](../.vscode/settings.json).
   * Monta tus llaves SSH (`~/.ssh`) y GPG (`~/.gnupg`) y ejecuta `dotnet restore` (`postCreateCommand`).

#### Paso 3: Ejecutar la API .NET 8

Abre la terminal integrada de VS Code (`Ctrl + ñ` o `` Ctrl + ` ``) y ejecuta:

```bash
make dev
```

*(Internamente ejecuta `dotnet watch run --project WebApiUpnInventario --urls http://0.0.0.0:5000`).*

Luego abre en el navegador de tu PC:

👉 **[http://localhost:5000/swagger](http://localhost:5000/swagger)**

---

### Forma 2: Modo Ligero desde Terminal WSL (Ahorro de RAM sin abrir VS Code en contenedor)

Si estás ejecutando el Frontend y el Backend al mismo tiempo en una PC con **8 GB de RAM**, puedes levantar el Backend directamente desde tu terminal de WSL sin abrir una segunda ventana de VS Code en contenedor (ahorrando ~1 GB de RAM):

```bash
cd ~/sites/cloud/UPN-INVENTARIO2-BACKEND
docker compose -f .devcontainer/docker-compose.yml up -d
make dev
```

Para apagar los contenedores cuando termines y liberar toda la memoria RAM:

```bash
cd ~/sites/cloud/UPN-INVENTARIO2-BACKEND
docker compose -f .devcontainer/docker-compose.yml stop
```

---

## 3. Comandos Disponibles (`Makefile`)

El archivo [`Makefile`](../Makefile) detecta automáticamente si lo estás ejecutando desde dentro del contenedor o desde tu terminal anfitriona (WSL/Linux):

| Comando | Descripción | Equivalente .NET / SQL |
| :--- | :--- | :--- |
| `make dev` | Levanta la API con *Hot Reload* en `0.0.0.0:5000` | `dotnet watch run --project WebApiUpnInventario --urls http://0.0.0.0:5000` |
| `make restore` | Restaura los paquetes NuGet del proyecto | `dotnet restore WebApiUpnInventario` |
| `make build` | Compila el proyecto .NET 8 | `dotnet build WebApiUpnInventario` |
| `make clean` | Limpia los artefactos de compilación (`bin/` y `obj/`) | `dotnet clean WebApiUpnInventario` |
| `make db-init` | Reinicia tablas, SPs y datos semilla en SQL Server | Ejecuta `sqlcmd -i /database/01_schema_and_seed.sql` |

---

## 4. Explorar las Tablas de SQL Server en VS Code

El proyecto ya incluye el perfil de conexión en [`.vscode/settings.json`](../.vscode/settings.json):

1. Haz clic en el ícono de **SQL Server** (cilindro de base de datos) en la barra lateral izquierda de VS Code.
2. En la sección **CONNECTIONS**, haz clic en **`UPN Inventario DB (Docker)`**:
   * **Servidor:** `db,1433` (dentro del contenedor) o `localhost,1433` (desde fuera de Docker)
   * **Base de datos:** `BD_INVENTARIO_UPN`
   * **Usuario:** `sa`
   * **Contraseña:** `UpnInventario2026!`
3. Despliega **Tables** (`dbo.Area`, `dbo.Inventario`, `dbo.Producto`, `dbo.TipoMovimiento`, `dbo.Unidad`, `dbo.Usuario`) o **Programmability → Stored Procedures** (`dbo.usp_*`).

---

## 5. Volúmenes y Persistencia (`.devcontainer/docker-compose.yml`)

| Origen (Host / Volumen) | Destino (Contenedor) | Propósito |
| :--- | :--- | :--- |
| `..` | `/home/web/sites/cloud/UPN-INVENTARIO2-BACKEND` | Código fuente sincronizado en tiempo real |
| `../database` | `/database:ro` | Scripts SQL de inicialización montados en el contenedor `db` y `db-init` |
| `~/.ssh` | `/home/web/.ssh:ro` | Llaves SSH en solo lectura para operaciones Git (`push` / `pull`) |
| `~/.gnupg` | `/home/web/.gnupg` | Llaves GPG para firma de commits (`export GPG_TTY=$(tty)`) |
| `mssql-data` | `/var/opt/mssql` | Datos persistentes de las tablas de SQL Server 2022 |
| `nuget-cache` | `/home/web/.nuget` | Caché persistente de paquetes NuGet descargados |
| `vscode-server` | `/home/web/.vscode-server` | Persistencia del servidor y extensiones instaladas de VS Code |

---

## 6. Solución de Problemas Frecuentes (Troubleshooting)

### 1. El navegador o VS Code se desconecta por falta de memoria en equipos de 8 GB de RAM (WSL2)
* **Causa:** Por defecto Windows asigna solo `3.7 GB` de RAM y `1.0 GB` de Swap a WSL2. Al levantar SQL Server + .NET + Flutter al mismo tiempo se llena el Swap.
* **Solución:**
  1. Crea o edita el archivo `C:\Users\<TuUsuario>\.wslconfig` en Windows con:
     ```ini
     [wsl2]
     swap=8GB
     ```
  2. Reinicia WSL desde PowerShell con `wsl --shutdown`.

### 2. Error al descargar imágenes de Docker (`failed to resolve source metadata` / `docker-credential-desktop.exe`)
* **Causa:** El puente de credenciales de Docker Desktop en WSL2 se ha colgado o no hay conexión de red en el motor de Docker.
* **Solución:**
  1. Verifica en `~/.docker/config.json` que no esté bloqueando `"credsStore": "desktop.exe"`.
  2. Reinicia Docker Desktop y ejecuta `wsl --shutdown` en PowerShell si el socket `/var/run/docker.sock` no responde.

### 3. Quiero restaurar la base de datos a su estado original
* **Solución:** Con el contenedor encendido, ejecuta en la terminal:
  ```bash
  make db-init
  ```
  Esto volverá a asegurar las tablas, procedimientos almacenados y datos semilla iniciales sin borrar tus nuevos registros.
