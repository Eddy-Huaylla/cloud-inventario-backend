# Contributing to UPN Inventario Backend

This document outlines the workflow, versioning, branching, and release standards for contributing to the **UPN Inventario Backend** (.NET 8 Web API).

---

## 🌿 Branching Strategy

This project follows the **GitFlow** model:

- `master` — Production-ready code. Every merge to `master` accompanied by a semantic tag (`*.*.*`) triggers the production deployment pipeline to Azure App Service.
- `develop` — Active integration branch for development.
- `feature/*` — Feature branches cut from `develop` and merged back into `develop` via pull/merge request.
- `hotfix/*` — Urgent production fixes branched directly from `master`.

---

## 🏷️ Release & Deployment Workflow (Semantic Versioning)

Production deployments to Microsoft Azure are strictly controlled through Git tags matching the Semantic Versioning pattern **`*.*.*`** (e.g., `1.0.0`, `1.0.1`, `1.1.0`):

1. Ensure all changes are committed and integrated into `master`.
2. Update [`CHANGELOG.md`](./CHANGELOG.md) moving items from `[Unreleased]` to the new release section `[X.Y.Z] - YYYY-MM-DD`.
3. Create an annotated, GPG-signed tag on `master`:
   ```bash
   git tag -s 1.0.0 -m "Release version 1.0.0"
   ```
4. Push the tag to GitHub:
   ```bash
   git push origin 1.0.0
   ```
5. GitHub Actions will automatically detect the tag, restore dependencies, compile the project in `Release` configuration, and deploy the binaries to **Azure App Service**.

---

## 🔒 Configuration & Secret Management

### Local Development
- Local database connection strings and development secrets belong in `WebApiUpnInventario/appsettings.Development.json` (ignored by Git) or are loaded automatically within the Dev Container via Docker Compose environment variables.
- The base `WebApiUpnInventario/appsettings.json` committed to Git only contains placeholder or container default configurations.

### Production (Azure App Service)
- **Never commit production passwords or credentials to Git.**
- Production connection strings are injected dynamically by Azure App Service via **Settings → Configuration / Environment variables**:
  - Connection String: `CadenaSQL`
  - Type: `SQLAzure`
- In Azure, App Service configuration values automatically override any matching keys in `appsettings.json` at runtime.

---

## 📝 Commit Style

Commit messages must adhere to the **Conventional Commits** specification:

```text
<type>(<scope>): <description>

[optional body]
```

- **Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`.
- Keep the subject line imperative, concise, and under 72 characters.
- Sign all commits using GPG (`git commit -S` or `commit.gpgsign = true`).

---

## 📋 Changelog Maintenance

This project follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
- Every functional change must include a bullet point under `## [Unreleased]` in [`CHANGELOG.md`](./CHANGELOG.md).
- Use standard sections: `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, `### Security`.
