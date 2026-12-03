#!/usr/bin/env bash
#
# Aprovisionamiento de la Practica 2 (Unidad 2 - Docker).
# Se ejecuta como root dentro de la VM mediante el provisioner de Vagrant.
#
# Pasos:
#   1. Desinstalar el software de la practica anterior (Apache de la unidad 1).
#   2. Instalar Docker.
#   3. Descargar el codigo de la aplicacion.
#   4. Construir la imagen y levantar los contenedores (app + PostgreSQL).
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuracion
# ---------------------------------------------------------------------------
APP_REPO="${APP_REPO:-https://github.com/Bramarcor/utn-devops-app.git}"
APP_BRANCH="${APP_BRANCH:-unidad-2}"
APP_DIR="/opt/appTp2"
IMAGE="utn-devops-app:latest"

# Dockerfile: se prefiere el de la carpeta compartida y, si no esta montada,
# el que Vagrant copia por SSH a /tmp.
DOCKERFILE="/vagrant/Dockerfile"
[ -f "$DOCKERFILE" ] || DOCKERFILE="/tmp/Dockerfile"

NETWORK="devops-net"
VOLUME="pgdata"

DB_USER="devops"
DB_PASSWORD="devops_pass"
DB_NAME="devopsdb"

log() { echo "==> $*"; }

export DEBIAN_FRONTEND=noninteractive

# ---------------------------------------------------------------------------
# 1. Limpieza de la practica anterior (unidad 1: Apache + app en /var/www)
# ---------------------------------------------------------------------------
log "Desinstalando el software de la unidad 1"
a2dissite devops.site >/dev/null 2>&1 || true
systemctl disable --now apache2 >/dev/null 2>&1 || true
apt-get purge -y 'apache2*' >/dev/null 2>&1 || true
apt-get autoremove -y >/dev/null 2>&1 || true
rm -rf /var/www/utn-devops-app /etc/apache2 /var/log/apache2 /tmp/devops.site.conf

# Contenedores de una ejecucion previa de esta practica.
# El volumen pgdata NO se borra: ahi viven los datos persistentes.
if command -v docker >/dev/null 2>&1; then
  docker rm -f devops-app devops-db >/dev/null 2>&1 || true
  docker network rm "$NETWORK" >/dev/null 2>&1 || true
fi

# Liberar el puerto de la aplicacion si quedo ocupado
if command -v fuser >/dev/null 2>&1; then
  fuser -k 8080/tcp >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------------------
# 2. Docker (repositorio oficial de Docker)
# ---------------------------------------------------------------------------
apt-get update
apt-get install -y ca-certificates curl gnupg git

if ! command -v docker >/dev/null 2>&1; then
  log "Instalando Docker"
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg

  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    > /etc/apt/sources.list.d/docker.list

  apt-get update
  apt-get install -y docker-ce docker-ce-cli containerd.io
else
  log "Docker ya esta instalado"
fi

systemctl enable --now docker
usermod -aG docker vagrant || true

# ---------------------------------------------------------------------------
# 3. Codigo de la aplicacion (rama indicada del repositorio)
# ---------------------------------------------------------------------------
log "Descargando la aplicacion ($APP_BRANCH)"
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" fetch --depth 1 origin "$APP_BRANCH"
  git -C "$APP_DIR" reset --hard FETCH_HEAD
else
  mkdir -p "$(dirname "$APP_DIR")"
  git clone --branch "$APP_BRANCH" --depth 1 "$APP_REPO" "$APP_DIR"
fi

# ---------------------------------------------------------------------------
# 4. Imagen y contenedores
# ---------------------------------------------------------------------------
log "Construyendo la imagen de la aplicacion"
docker build -f "$DOCKERFILE" -t "$IMAGE" "$APP_DIR"

docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK"
docker volume inspect "$VOLUME" >/dev/null 2>&1 || docker volume create "$VOLUME"

log "Levantando el contenedor de la base de datos"
docker run -d --name devops-db --restart unless-stopped \
  --network "$NETWORK" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -e POSTGRES_DB="$DB_NAME" \
  -v "$VOLUME":/var/lib/postgresql/data \
  postgres:16-alpine

log "Esperando a que PostgreSQL acepte conexiones"
for _ in $(seq 1 30); do
  if docker exec devops-db pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

log "Levantando el contenedor de la aplicacion"
docker run -d --name devops-app --restart unless-stopped \
  --network "$NETWORK" \
  -p 8080:8080 \
  -e DB_HOST=devops-db \
  -e DB_PORT=5432 \
  -e DB_USER="$DB_USER" \
  -e DB_PASSWORD="$DB_PASSWORD" \
  -e DB_NAME="$DB_NAME" \
  "$IMAGE"

log "Aprovisionamiento finalizado: http://localhost:8080"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
