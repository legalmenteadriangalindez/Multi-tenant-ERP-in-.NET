# Bases de datos del ERP SaaS

El paquete contiene el modelo PostgreSQL de plataforma y la base operativa compartida. La estructura se conserva a partir del handoff y se reorganiza en objetos SQL por responsabilidad.

**Estado de entrega: pendiente de aprobación funcional y de revisión de seguridad para producción.** La instalación estructural se verificó en PostgreSQL 17.12. El alcance de las pruebas y las limitaciones están en [el informe](docs/validation-report.md).

## Instalación

Se requiere PostgreSQL 15 o posterior, `psql` y una cuenta administradora para el bootstrap. Desde el directorio que contiene `database/` se ejecuta

```powershell
psql -X -v ON_ERROR_STOP=1 -d postgres -f .\database\install_all.psql
```

El instalador crea las bases ausentes y aborta si encuentra objetos de aplicación existentes. No ejecuta borrados. La instalación interrumpida requiere revisar la base parcial antes de continuar. Consulte [instalación](docs/installation.md).

## Documentación

- [Arquitectura](docs/architecture.md)
- [Auditoría inicial](docs/initial-audit.md), [auditoría final](docs/final-audit.md) y [registro de cambios](docs/reconstruction-log.md)
- [Diccionario](docs/data-dictionary.md) y [relaciones](docs/relationships.md)
- [Seguridad](docs/security-model.md) y [roles](docs/roles-and-permissions.md)
- [Reglas](docs/business-rules.md), [decisiones propuestas](docs/decisions-proposed.md) y [pendientes](docs/pending-business-rules.md)
- [Rutinas](docs/procedure-catalog.md), [índices](docs/index-catalog.md) y [vistas](docs/views-catalog.md)

El paquete requiere vincular cada identidad LOGIN con su actor y permisos antes del uso. Las credenciales se administran por un canal externo. Las pruebas de seguridad crean datos sintéticos y deben ejecutarse en bases desechables.

