#!/bin/bash


ruta_proyecto=$(find $HOME -type d -name BADAFBLNG)
LOG_FILE="$ruta_proyecto/logs/logs_despliegue.txt"

log() {
    local NIVEL="$1"
    local MENSAJE="$2"
    local FECHA
    FECHA=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$FECHA] [$NIVEL] $MENSAJE" >> "$LOG_FILE"
    echo "$MENSAJE"
}

echo $LOG_FILE
