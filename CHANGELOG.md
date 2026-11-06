# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-11-06

### Added

- Initial release of the Inventory Management REST API built on ASP.NET Core (.NET 8).
- Authentication module with user validation (`/api/Logueo/LogueoUsuario/{codUsuario}/{dscClave}`).
- Catalog endpoints for movement types, measurement units, warehouse areas, and users (`/api/Combos`).
- Product catalog management with stock balance and automatic code generation (`/api/Producto`).
- Inventory movement tracking supporting entry (`ING`) and exit (`SAL`) operations with stock validation (`/api/Inventario`).
- Interactive OpenAPI / Swagger documentation enabled across all deployment environments (`/swagger`).
- Database schema, 11 stored procedures, and initial seed data for Microsoft SQL Server 2022 (`BD_INVENTARIO_UPN`).
- Automated Dev Container environment with .NET 8 SDK, SQL Server 2022 container, and Makefile task runner.
- Continuous deployment workflow targeting Azure App Service triggered on Semantic Versioning tags (`*.*.*`).
