# Arquitectura de Infraestructura y Despliegue en Microsoft Azure

Este documento detalla la arquitectura en la nube (**Microsoft Azure**) para el Backend del Sistema de Inventario (`WebApiUpnInventario`), incluyendo el diseño de **seguridad en red interna**, el **catálogo de servicios habilitados**, el **análisis de costos/facturación** (con *Azure for Students* / capa gratuita) y el **paso a paso de configuración**.

---

## 1. Diagrama de Arquitectura en Azure (PaaS + Red Interna)

La solución utiliza un modelo **PaaS (*Platform as a Service*)** donde únicamente el `Azure App Service` (API REST) está expuesto a internet mediante HTTPS (`443`), mientras que la base de datos `Azure SQL Database` se encuentra protegida y solo acepta conexiones internas desde la subred privada del Backend.

```mermaid
flowchart LR
    Client["📱 Cliente Flutter\n(Web / Android)"] -->|"HTTPS - Puerto 443"| WebApp["☁️ Azure App Service\n(.NET 8 Web API)\nPlan B1 Basic"]

    subgraph RG["📦 Resource Group: rg-upn-inventario"]
        WebApp
        subgraph VNet["🔒 Azure Virtual Network: 10.0.0.0/16"]
            SubnetApp["Subred: snet-backend\n10.0.1.0/24\nVNet Integration + Service Endpoint"]
            WebApp --- SubnetApp
        end
        SubnetApp ==>|"Tráfico 100% Interno - Puerto 1433"| SQL[("🗄️ Azure SQL Database\nBD_INVENTARIO_UPN\nAcceso Público Bloqueado")]
    end
```

---

## 2. Catálogo de Servicios Habilitados y Análisis de Costos

A continuación se detallan todos los recursos que se aprovisionan en Azure, su rol técnico en el proyecto, su modalidad gratuita y en qué casos generan cobro:

| # | Servicio en Azure | Categoría | Función en el Proyecto | ¿Es Gratis o Cobra? | ¿En qué momento empieza a cobrar? |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Resource Group** *(Grupo de recursos)* | Administración | Contenedor lógico que agrupa todos los recursos del sistema para administrar permisos, ciclo de vida y facturación en conjunto. | **100% Gratis siempre** | **Nunca cobra.** |
| **2** | **App Service Plan** *(Plan de App Service)* | Cómputo (Infraestructura subyacente) | Define la capacidad de cómputo (vCPU, memoria RAM y escalamiento) donde se ejecuta la Web API. | • **Plan `F1 (Free)`:** Gratis siempre ($0).<br>• **Plan `B1 (Basic)`:** **Gratis por 12 meses** (750 h/mes) con *Azure for Students*. | • **`F1`:** Nunca cobra, pero **no soporta Red Virtual (`VNet`)** y tiene límite de 60 min de CPU/día.<br>• **`B1`:** Soporta Red Virtual y *Always On*. Cobra (**~$13 USD/mes**) solo si creas más de 1 instancia o al finalizar los 12 meses gratuitos. |
| **3** | **Azure App Service (Web App)** | PaaS Web / API | Aloja y publica el código compilado en **.NET 8 (Linux/Windows)**, gestiona variables de entorno (`CadenaSQL`), CORS y certificado SSL/HTTPS (`*.azurewebsites.net`). | **Gratis** (incluido dentro del *App Service Plan*). | No tiene cobro independiente; su costo está cubierto por el *App Service Plan* asociado. |
| **4** | **Azure SQL Server** *(Servidor lógico)* | Administración de BD | Punto central de administración para las bases de datos: gestiona credenciales de administrador, reglas de firewall y políticas de red. | **100% Gratis siempre** | **Nunca cobra** por sí mismo; solo se facturan las bases de datos creadas dentro de él. |
| **5** | **Azure SQL Database** (`BD_INVENTARIO_UPN`) | Base de Datos Relacional (PaaS) | Motor SQL Server donde se almacenan las 6 tablas (`Producto`, `Inventario`, `Usuario`, `Area`, `Unidad`, `TipoMovimiento`) y los 11 *Stored Procedures* (`usp_*`). | • **Con *Free Offer* (Serverless):** Gratis 100,000 seg vCore/mes y 32 GB.<br>• **Plan `Basic` (5 DTU):** ~$4.90 USD/mes. | • Con la **Oferta Gratuita Serverless** es **$0/mes** si se mantiene marcada la opción *"Auto-pause database until next month"* al alcanzar la cuota mensual.<br>• En el plan **`Basic` (5 DTU)** consume ~$0.16 USD/día del crédito estudiantil ($100 USD). |
| **6** | **Azure Virtual Network (VNet)** | Redes y Seguridad | Red privada virtual (`10.0.0.0/16`) que permite que el `App Service` se comunique con `Azure SQL Database` sin pasar por internet público. | **100% Gratis** (hasta 1,000 VNets por suscripción). | La VNet y los *Service Endpoints* (`Microsoft.Sql`) son **100% gratuitos**. Solo genera cobro si se agregan recursos de pago como *Private Endpoint* (~$7.30/mes), *NAT Gateway* o *VPN Gateway*. |

---

## 3. Opciones de Seguridad de Red (App Service ↔ Azure SQL)

Para restringir el acceso a la base de datos y asegurar que solo el Backend pueda consultarla, existen **3 niveles de configuración en Azure**:

### Nivel 1: Red Interna con `VNet Integration` + `Service Endpoint` (**Recomendado — Costo $0**)
* **Cómo funciona:**
  1. El `App Service` (en plan `B1`) se integra a una subred (`snet-backend`) de la `Azure Virtual Network`.
  2. En la subred `snet-backend` se habilita el **Service Endpoint `Microsoft.Sql`** (gratuito).
  3. En la configuración de red del `Azure SQL Server`, se agrega una **Regla de Red Virtual (*Virtual Network Rule*)** que autoriza únicamente el tráfico proveniente de `snet-backend`, deshabilitando el acceso desde cualquier otra IP externa.
* **Ventaja:** Todo el tráfico viaja por la red troncal privada (*backbone*) de Microsoft Azure con **$0.00 USD de costo adicional**.

### Nivel 2: Red Interna con `Private Endpoint` + `Private DNS Zone` (**Estándar Corporativo/Bancario — ~$7.80 USD/mes**)
* **Cómo funciona:**
  1. Se deshabilita al 100% el acceso público del `Azure SQL Server` (`Public network access: Disabled`).
  2. Se crea un **`Private Endpoint`** (interfaz de red privada con IP interna `10.0.2.4`) conectado a la base de datos y una **`Private DNS Zone`** (`privatelink.database.windows.net`).
* **Consideración de costos:** A diferencia del *Service Endpoint*, el recurso `Private Endpoint` tiene un costo fijo en Azure de **~$0.01 USD/hora (~$7.30 USD/mes)** más **~$0.50 USD/mes** por la zona DNS privada.

### Nivel 3: Firewall de Servicios de Azure (**Para Plan Gratuito `F1` — Costo $0**)
* **Cómo funciona:**
  1. Si se utiliza el plan `F1 (Free)` en el `App Service` (el cual no permite unirse a una `VNet`), en el firewall del `Azure SQL Server` se activa únicamente la casilla **`Allow Azure services and resources to access this server`**.
  2. La comunicación viaja cifrada por TLS (`Encrypt=True`) dentro del centro de datos de Azure sin abrir rangos de IP públicos a internet.

---

## 4. Guía Paso a Paso de Despliegue en Azure

### Paso 1: Crear la Red Virtual (`VNet`)
1. En el portal de Azure, buscar **Virtual networks** → **Create**.
2. **Resource Group:** `rg-upn-inventario` | **Name:** `vnet-upn-inventario` | **Region:** `East US` (o la misma región donde crearás la Web App y SQL).
3. En la pestaña **IP addresses**, configurar una subred llamada `snet-backend` (`10.0.1.0/24`):
   * En **Subnet delegation**, delegar a **`Microsoft.Web/serverFarms`**.
   * En **Service endpoints**, seleccionar **`Microsoft.Sql`**.

### Paso 2: Crear `Azure SQL Database` y Cargar el Esquema Inicial
1. Buscar **SQL databases** → **Create**.
2. Seleccionar el grupo `rg-upn-inventario`, nombre de base de datos **`BD_INVENTARIO_UPN`** y crear un servidor lógico (ej. `sql-upn-inventario.database.windows.net`).
3. Activar el banner **Apply free offer** (Serverless con *Auto-pause*) o seleccionar el plan **`Basic (5 DTU)`**.
4. **Inicializar las tablas y Stored Procedures:**
   * En la pestaña **Networking** del servidor SQL, agregar temporalmente tu IP actual (`Add your client IPv4 address`).
   * Conectarse desde la extensión **SQL Server (`mssql`)** de VS Code o desde el **Query editor** del portal de Azure y ejecutar el script [`database/01_schema_and_seed.sql`](../database/01_schema_and_seed.sql).
   * Una vez creadas las tablas y los 11 procedimientos almacenados, eliminar tu IP del firewall y agregar en **Virtual networks** la subred **`vnet-upn-inventario / snet-backend`**.

### Paso 3: Crear `Azure App Service` y Configurar `CadenaSQL`
1. Buscar **App Services** → **Create** → **Web App**.
2. **Runtime stack:** `.NET 8 (LTS)` | **Operating System:** `Linux` | **Pricing Plan:** `Basic B1` (o `Free F1`).
3. En la pestaña **Networking**, activar **Enable virtual network integration** y seleccionar `vnet-upn-inventario` → `snet-backend`.
4. Una vez creado el App Service, ir a **Settings → Environment variables → Connection strings** y agregar:
   * **Name:** `CadenaSQL`
   * **Value:**
     ```text
     Server=tcp:<tu-servidor>.database.windows.net,1433;Initial Catalog=BD_INVENTARIO_UPN;Persist Security Info=False;User ID=<tu-usuario>;Password=<tu-password>;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;
     ```
   * **Type:** `SQLAzure`
5. Desplegar el proyecto [`WebApiUpnInventario`](../WebApiUpnInventario/WebApiUpnInventario.csproj) y verificar la documentación en:
   * `https://<tu-app>.azurewebsites.net/swagger`

---

## 5. Resumen Ejecutivo para Sustentación / Exposición

> *"La infraestructura del Backend en Microsoft Azure está diseñada bajo una arquitectura **PaaS segura y de costo optimizado ($0 con Azure for Students)**:*
> 1. ***Cómputo (`Azure App Service` sobre plan `B1`):** Ejecuta la Web API en `.NET 8` bajo Linux, exponiendo únicamente el puerto `443` (HTTPS) hacia la aplicación cliente en Flutter.*
> 2. ***Datos (`Azure SQL Database`):** Aloja la base de datos `BD_INVENTARIO_UPN` con sus 6 tablas y 11 procedimientos almacenados utilizando la oferta Serverless gratuita con autopausa automática para evitar cargos inesperados.*
> 3. ***Seguridad en Red (`Azure Virtual Network` + `Service Endpoints`):** El `App Service` se integra a una subred privada (`snet-backend`) con un Service Endpoint `Microsoft.Sql`. El servidor de base de datos bloquea el tráfico de internet público y solo acepta conexiones originadas dentro de la subred interna del App Service, logrando aislamiento de red empresarial sin incurrir en el costo adicional de un Private Endpoint."*
