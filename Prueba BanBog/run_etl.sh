#!/usr/bin/env bash
set -euo pipefail

# Argumento de entrada: ruta
ACTION="${1:-}"; [[ -n "${ACTION}" ]] || exit 1
[[ $# -ge 2 ]] && PROJECTS_DIR="$2"

# Variables de configuración
PROJECTS_DIR="${PROJECTS_DIR:-/home/andres/PersonalProyects}"
PROJECT_NAME="Prueba BanBog"
CRON_TZ_VALUE="${CRON_TZ_VALUE:-America/Bogota}"
CRON_SCHEDULE="${CRON_SCHEDULE:-* * * * *}" #Ejecución automática cada minuto
WORK_DIR="${PROJECTS_DIR}/${PROJECT_NAME}"
SCRIPT_PATH="${WORK_DIR}/__init__.py"
LOG_FILE="${WORK_DIR}/run_etl.log"

# Python/venv/paquetes
PY_VERSION="${PY_VERSION:-3.13}"                    # ej: 3.13 / 3.10 / 3.8
PY_BIN="/usr/bin/python${PY_VERSION}"
APT_PY_VENV="python${PY_VERSION}-venv"
VENV_DIR="${VENV_DIR:-$HOME/.venvs/banbog}"
PACKAGES="${PACKAGES:-pandas}"   

require() {
  command -v crontab >/dev/null
  [[ -d "$WORK_DIR" ]] || exit 1
  mkdir -p "$(dirname "$LOG_FILE")"
  : > "$LOG_FILE"
}

ensure_python_venv() {
  # Instala python X.Y y su paquete venv
  sudo apt update
  sudo apt install -y "python${PY_VERSION}" "${APT_PY_VENV}"
  command -v "$PY_BIN" >/dev/null
}

create_or_reset_venv_and_deps() {
  [[ -d "$VENV_DIR" ]] && rm -rf -- "$VENV_DIR"
  "$PY_BIN" -m venv "$VENV_DIR"
  /bin/bash -lc "source \"$VENV_DIR/bin/activate\" \
    && python -m pip install -U pip setuptools wheel \
    && python -m pip install $PACKAGES"
}

deps() {
  ensure_python_venv
  create_or_reset_venv_and_deps
}

build_cmd() {
  printf "/bin/bash -lc 'cd \"%s\" && source \"%s/bin/activate\" && python \"%s\"' >> \"%s\" 2>&1" \
    "$WORK_DIR" "$VENV_DIR" "$SCRIPT_PATH" "$LOG_FILE"
}

install() {
    # crea un ambiente virtual con las dependencias. python 3.13 y pandas
    deps
    #Instalamos la ejecución automática
    require
    local CMD;
    CMD="$(build_cmd)"
    {
      echo "CRON_TZ=$CRON_TZ_VALUE"
      echo "SHELL=/bin/bash"
      echo "PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
      echo "$CRON_SCHEDULE $CMD"
    } | crontab -
    echo "Cron instalado";
}

status()    { crontab -l || true; }
uninstall() { 
    crontab -r || true; 
    echo "Cron desinstalado";
    #Eliminamos el entorno virtual
    if [[ -n "${VENV_DIR:-}" && -d "$VENV_DIR" ]]; then
    rm -rf -- "$VENV_DIR"
  fi
   echo "$VENV_DIR desinstalado";
}

tail_log(){ tail -n 100 "${LOG_FILE}"
}
case "$ACTION" in
  deps)       deps ;;
  install)    install ;;
  status)     status ;;
  uninstal|uninstall) uninstall ;;
  tail_log)     tail_log ;;
  *) exit 1 ;;
esac