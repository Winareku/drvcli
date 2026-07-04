# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/).

## [1.0.0] - 2026-07-03

### Added
- Primera versión unificada de la suite: `dvrcli init`, `dvrcli check`,
  `dvrcli import`, `dvrcli web`.
- Menú interactivo al ejecutar `dvrcli` sin argumentos.
- Instalador (`install.sh`) y desinstalador (`uninstall.sh`).

### Changed
- Migración desde scripts independientes (`drinit`, `drcheck`, `drimport`,
  `drweb`) hacia un único ejecutable con subcomandos.
- Lógica compartida extraída a `lib/utils.sh` y `lib/project.sh`.
- Cada comando ahora vive en su propia función `cmd_*` dentro de
  `lib/commands.sh`, sin duplicación entre `import` y `web`.

### Notes
- No se modificó el comportamiento funcional de ningún comando respecto
  a los scripts originales.
