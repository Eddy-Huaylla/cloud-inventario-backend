.PHONY: help dev start restore build clean db-init

PORT ?= 5000
CONTAINER ?= upn-inventario2-backend-app
DB_CONTAINER ?= upn-inventario2-backend-db

ifeq ($(wildcard /.dockerenv),)
	RUN = docker exec -it $(CONTAINER) zsh -ic
else
	RUN =
endif

help: ## Muestra los comandos disponibles
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-12s\033[0m %s\n", $$1, $$2}'

dev: ## Levanta la API .NET 8 con Hot Reload en http://localhost:5000/swagger
ifdef RUN
	$(RUN) "dotnet watch run --project WebApiUpnInventario --urls http://0.0.0.0:$(PORT)"
else
	dotnet watch run --project WebApiUpnInventario --urls http://0.0.0.0:$(PORT)
endif

start: dev ## Alias de 'make dev'

restore: ## Restaura los paquetes NuGet del proyecto
ifdef RUN
	$(RUN) "dotnet restore WebApiUpnInventario"
else
	dotnet restore WebApiUpnInventario
endif

build: ## Compila el proyecto .NET 8
ifdef RUN
	$(RUN) "dotnet build WebApiUpnInventario"
else
	dotnet build WebApiUpnInventario
endif

clean: ## Limpia los artefactos de compilación
ifdef RUN
	$(RUN) "dotnet clean WebApiUpnInventario"
else
	dotnet clean WebApiUpnInventario
endif

db-init: ## Ejecuta el script SQL de tablas, SPs y datos semilla en el contenedor SQL Server
	docker exec -it $(DB_CONTAINER) /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P 'UpnInventario2026!' -i /database/01_schema_and_seed.sql
