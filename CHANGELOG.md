# Historial de cambios

Todos los cambios relevantes del proyecto se registran en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [versionado semántico](https://semver.org/lang/es/): `MAYOR.MENOR.PARCHE`. Cada versión corresponde a una entrega del curso y está etiquetada en GitHub (`v1.0.0`, `v1.1.0`, `v1.2.0`).

## [1.2.0] - 2026-12-05

Entrega final: integración continua en la nube con GitHub Actions y CircleCI, además de Jenkins.

### Agregado

- Endpoint `GET /notes/:id` para consultar una nota: 200 si existe, 404 si no existe y 400 si el id no es válido (`1ba4f38`, PR #1).
- La prueba de ida y vuelta lee la nota recién creada por su id contra PostgreSQL real (`780b65b`).
- Reporte JUnit de las pruebas unitarias en `reports/junit.xml` (`39bfa73`) y script `scripts/unit-tests.sh` compartido por los tres pipelines.
- Jenkins publica el reporte JUnit y muestra la tendencia de pruebas entre builds (`15ffb68`).
- Pipeline de CircleCI con los jobs `build-test` y `publish`; este último publica en Docker Hub las imágenes probadas de `main` con la versión, el commit y `latest` (`d78b7d4`).
- `CHANGELOG.md` y etiquetas de versión en GitHub.

### Cambiado

- GitHub Actions ejecuta las mismas pruebas que Jenkins: unitarias, integración dentro de `app-net` e ida y vuelta, y guarda el reporte JUnit como artefacto (`7c40967`).
- README con los tres pipelines, las insignias de estado y las imágenes publicadas (`32a3d56`).
- Las imágenes `ci-poli-api`, `ci-poli-db` y `ci-poli-smoke` pasan a la etiqueta `1.2.0`.

### Corregido

- La consulta de nota por id usaba la columna `createdAt`, que no existe en PostgreSQL; ahora usa `created_at`. Las pruebas unitarias pasaban con la base de datos falsa y el error lo detectó la prueba de integración en los tres servicios de CI (`3124052`).
- CircleCI rechazaba el reporte JUnit porque los casos de prueba no estaban dentro de un `<testsuite>`; las pruebas se agruparon en una suite (`09529c8`).

## [1.1.0] - 2026-11-21

Entrega 2: pipeline de Jenkins en contenedor con disparo automático.

### Agregado

- Pruebas unitarias de los endpoints con `node:test` y una base de datos falsa (`2419895`).
- Dockerfile multietapa de la api con una etapa `test` (`623de31`).
- Imagen propia de PostgreSQL con `init.sql` incluido (`6fa16b0`).
- Servicio `smoke` que prueba la api por nombre de servicio dentro de `app-net` (`472d383`).
- Imagen de Jenkins LTS con el cliente de Docker, Compose y los plugins del pipeline (`5116210`), y Buildx para construir con BuildKit (`c365cb6`).
- `Jenkinsfile` con las etapas Checkout, Build y Test, el bloque `post` y el disparador Poll SCM (`5d6023c`).
- Validación que rechaza notas con texto vacío o solo espacios (`82b45cf`).

### Cambiado

- La app de Express se separó del arranque del servidor para poder probarla (`adf9ab8`).
- `init.sql` ya no se monta desde el anfitrión: viaja dentro de la imagen de la base de datos (`6fa16b0`).
- README con la sección de Jenkins y de pruebas (`6b573a2`).

### Corregido

- `POST /notes` sin el campo `text` respondía 500 por llamar a `trim()` sobre `undefined`; ahora responde 400 (`4e2fc52`).

## [1.0.0] - 2026-11-08

Entrega 1: dos contenedores que se comunican por nombre de servicio.

### Agregado

- API REST de notas con Express y `pg`, con los endpoints `/health`, `GET /notes` y `POST /notes` (`9d56974`).
- Dockerfile de la api sobre `node:24.22.2-alpine` con versión fija (`aac7d83`) y `.dockerignore` (`b3be92c`).
- Script de inicialización de la tabla `notes` (`e65d473`).
- Orquestación con Docker Compose: red `app-net`, volumen `pgdata` y healthcheck de la base de datos (`4819e8c`).
- Prueba de ida y vuelta api → db (`6049860`).
- Flujo de GitHub Actions que construye las imágenes y prueba la comunicación (`dfc2518`).
- README con la arquitectura y los comandos (`0aa4fc0`).

[1.2.0]: https://github.com/sneyderdev/ci-poli-docker/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/sneyderdev/ci-poli-docker/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/sneyderdev/ci-poli-docker/releases/tag/v1.0.0
