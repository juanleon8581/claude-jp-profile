# Changelog — mp

## [4.0.0] - 2026-12-01

### Changed
- **Incompatible:** `flow-auto` cambia el orden de las primeras fases: Exploración, Propuesta, Revisión y recién entonces Taiga. En las tres primeras no se toca Taiga (6ebbdb1).
- **Incompatible:** `flow-auto start` abre la exploración y ya no crea tickets; `intake` pasa a la Fase 4 y redacta la historia de usuario a partir de los artefactos aprobados (6ebbdb1).
- `apply` y el modo confianza exigen la Fase 4 hecha (6ebbdb1).
- Antes del cierre (Fase 7) se entrega un informe que requiere aprobación explícita (6ebbdb1).
- `flow-documenter` documenta a partir de los artefactos aprobados (6ebbdb1).

### Added
- Modo confianza (`flow-auto trust`) y subcomando `flow-auto intake` (6ebbdb1).

### Removed
- **Incompatible:** las tasks pre-spec previas a la especificación (6ebbdb1).

## [3.0.0] - 2026-11-03

### Changed
- **Incompatible:** se elimina la skill `flow`; su contenido pasa entero a `flow-auto`, que ahora es la única skill del flujo (`/flow` queda como alias) (6b8ed89).
- `flow-auto` separa `explore` de `propose`: explore es solo conversación, se ejecuta `/opsx:explore` de forma explícita con el arquitecto y el diseñador, y los artefactos de OpenSpec los construye `opsx:propose` solo por orden del usuario (6b8ed89).
- Los agentes `flow-*`, `/mp:init`, `project-check` y `flow-architecture` hablan solo de `flow-auto` (6b8ed89).

### Added
- Subcomando `flow-auto propose` (6b8ed89).

## [2.0.0] - 2026-10-22

### Changed
- **Incompatible:** los comandos de commit, release, doctor y promote pasan de `/mp:*` a `/mp-core:*`. `mp` declara `mp-core` como dependencia. `/mp:init` y `/mp:flow-auto` no cambian.
- Los agentes de UI y de pruebas manuales (`flow-designer`, `flow-ui-coder`, `flow-ui-refiner`, `flow-manual-tester`) pasan a `mp-core` como `ui-designer`, `ui-coder`, `ui-refiner` y `manual-tester`; `flow-auto` los invoca con su nuevo nombre.
- `flow-documenter` redacta con la skill `humanizer`.

## [1.7.0]

Última línea 1.x: el comando promote llevaba a un PR los cambios hechos en caliente. Historial anterior en `git log -- plugins/mp`.
