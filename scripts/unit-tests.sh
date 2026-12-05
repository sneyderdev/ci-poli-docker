#!/usr/bin/env sh
# Ejecuta las pruebas unitarias en la imagen ci-poli-api:test y copia el reporte JUnit a ./reports.
# Se usa docker cp en lugar de un volumen porque en Jenkins el Docker del host no ve el workspace del contenedor.
set -u

NAME="ci-poli-unit-$$"

docker run --name "$NAME" ci-poli-api:test
status=$?

mkdir -p reports
docker cp "$NAME:/app/reports/." reports/
docker rm "$NAME" > /dev/null

exit "$status"
