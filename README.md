# ci-poli-docker

[![GitHub Actions](https://github.com/sneyderdev/ci-poli-docker/actions/workflows/ci.yml/badge.svg)](https://github.com/sneyderdev/ci-poli-docker/actions/workflows/ci.yml)
[![CircleCI](https://dl.circleci.com/status-badge/img/circleci/LKZmFiFZt4tGcNQcccqTg9/6JQo9twHUyiCrKjmri9Wfg/tree/main.svg?style=shield)](https://dl.circleci.com/status-badge/redirect/circleci/LKZmFiFZt4tGcNQcccqTg9/6JQo9twHUyiCrKjmri9Wfg/tree/main)

Proyecto de integración continua: dos contenedores Docker que se comunican por nombre de servicio dentro de una red propia.

| Servicio | Papel | Imagen |
|---|---|---|
| `api` | API REST de notas (Node.js + Express) | Dockerfile propio sobre `node:24.22.2-alpine3.24` |
| `db` | Base de datos PostgreSQL con volumen persistente | Dockerfile propio sobre `postgres:17.11-alpine3.24` con `init.sql` incluido |

```
Host ──:3000──▶ api ──── db:5432 ────▶ db
                 └──── red app-net ────┘     volumen pgdata
```

La `api` se conecta a la base de datos usando el nombre del servicio (`DB_HOST=db`), resuelto por el DNS interno de Docker. El puerto de `db` no se publica en el host.

## Estructura

```
api/                 Servicio 1: API Node.js (Dockerfile, código y pruebas unitarias)
db/                  Servicio 2: imagen de PostgreSQL con el script de inicialización
docker-compose.yml   Orquestación de los dos servicios y del servicio de prueba smoke
scripts/             Pruebas: unitarias con reporte JUnit y de ida y vuelta (y su imagen)
jenkins/             Imagen y compose de Jenkins
Jenkinsfile          Pipeline de Jenkins
.github/workflows/   Pipeline de GitHub Actions
.circleci/           Pipeline de CircleCI (incluye la publicación en Docker Hub)
.env.example         Plantilla de variables de entorno
```

## Requisitos

- Docker 24 o superior con Docker Compose v2

## Cómo levantar los contenedores

```bash
git clone https://github.com/sneyderdev/ci-poli-docker.git
cd ci-poli-docker
cp .env.example .env        # y cambie POSTGRES_PASSWORD
docker compose up -d --build
docker compose ps
```

## Prueba de comunicación

Guardar una nota (la `api` la escribe en `db`):

```bash
curl -X POST http://localhost:3000/notes \
  -H "Content-Type: application/json" \
  -d '{"text":"Hola desde la API"}'
```

Leerla de vuelta (la `api` la consulta en `db`):

```bash
curl http://localhost:3000/notes
```

O ejecutar la prueba automática desde el host:

```bash
sh scripts/smoke-test.sh
```

O desde dentro de la red `app-net`, llegando a la api por su nombre de servicio:

```bash
docker compose --profile test run --rm smoke
```

## Pruebas unitarias

```bash
docker build --target test -t ci-poli-api:test ./api
sh scripts/unit-tests.sh     # deja el reporte JUnit en reports/junit.xml
```

## Comandos útiles

```bash
docker compose build                       # construir imágenes
docker compose logs -f api                 # ver logs de la api
docker compose exec api getent hosts db    # resolución DNS del servicio db
docker network inspect ci-poli_app-net     # inspeccionar la red
docker compose down                        # detener (conserva los datos)
docker compose down -v                     # detener y borrar el volumen
```

## Endpoints

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/health` | Verifica la conexión con `db` |
| GET | `/notes` | Lista las notas |
| GET | `/notes/:id` | Devuelve una nota; 404 si no existe, 400 si el id no es válido |
| POST | `/notes` | Crea una nota: `{ "text": "..." }` |

## Integración continua con Jenkins

Jenkins corre en un contenedor (`jenkins/jenkins:2.580.2-lts-jdk21` con el cliente de Docker y los plugins preinstalados) y usa el Docker del host a través del socket montado.

```bash
docker compose -f jenkins/docker-compose.yml up -d --build
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

Luego se abre http://localhost:8080. El [Jenkinsfile](Jenkinsfile) define las etapas:

| Etapa | Qué hace |
|---|---|
| Checkout | Descarga el código de GitHub |
| Build | Construye las imágenes `ci-poli-api`, `ci-poli-db` y `ci-poli-smoke`, y la imagen de pruebas de la api |
| Test | Ejecuta las pruebas unitarias, levanta el compose y verifica que la api llega a `db` por nombre de servicio |
| post | Publica el reporte JUnit, muestra los logs si algo falla y siempre apaga los contenedores y borra el volumen |

El pipeline revisa GitHub cada dos minutos (Poll SCM) y se ejecuta con cada push. La clave de la base de datos se guarda en Jenkins como credencial `ci-poli-db-password` (tipo *Secret text*) y nunca está escrita en el repositorio.

## Integración continua en la nube

Los tres pipelines ejecutan las mismas pruebas: unitarias, integración dentro de `app-net` e ida y vuelta.

| Servicio | Archivo | Disparo | Además |
|---|---|---|---|
| Jenkins | [Jenkinsfile](Jenkinsfile) | Poll SCM cada 2 minutos sobre `main` | Tendencia de pruebas JUnit |
| GitHub Actions | [ci.yml](.github/workflows/ci.yml) | Cada push y pull request | Reporte JUnit como artefacto |
| CircleCI | [config.yml](.circleci/config.yml) | Cada push a cualquier rama | Publica en Docker Hub lo que llega a `main` |

### Imágenes publicadas

CircleCI publica las imágenes probadas en Docker Hub con tres etiquetas: la versión, el commit (`sha-xxxxxxx`) y `latest`.

```bash
docker pull sneyderbdev/ci-poli-api:latest
docker pull sneyderbdev/ci-poli-db:latest
```

Las credenciales (`DOCKERHUB_USERNAME` y `DOCKERHUB_TOKEN`) viven en el contexto `dockerhub` de CircleCI y solo las recibe el job `publish`.
