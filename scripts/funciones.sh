#!/bin/bash

RUTA_PROYECTO=$(find $HOME -type d -name BADAFBLNG)
LOG_FILE="$RUTA_PROYECTO/logs/logs_despliegue.txt"

log() {
    local NIVEL="$1"
    local MENSAJE="$2"
    local FECHA
    FECHA=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$FECHA] [$NIVEL] $MENSAJE" >> "$LOG_FILE"
    echo "$MENSAJE"
}

estructura_inicial() {
    log "INFO" "chequeando que la carpeta logs exista"
    if [ -d "${RUTA_PROYECTO}/logs" ]; then
        log "INFO" "La carpeta logs existe"
        log "INFO" "No hacemos nada"
    else
        log "WARN" "Creando carpeta logs"
        mkdir -p "${RUTA_PROYECTO}/logs"
        chown ed:ed "${RUTA_PROYECTO}/logs"
        chmod 755 "${RUTA_PROYECTO}/logs"
        log "INFO" "Creamos la carpeta ${RUTA_PROYECTO}/logs"
    fi
}

instalar_paqueteria(){
    log "INFO" "Instalando python 3, pip env nginx y git"
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq > /dev/null 2>&1 && \
    apt-get install -y -qq python3 python3-pip python3-venv nginx git > /dev/null 2>&1
    log "INFO" "Paqueteria instalada"
}
