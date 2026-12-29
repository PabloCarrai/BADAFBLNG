#!/bin/bash

RUTA_PROYECTO=$(find /home/ -type d -name BADAFBLNG)
LOG_FILE="$RUTA_PROYECTO/logs/logs_despliegue.txt"

REPO_URL="https://github.com/roxsross/devops-static-web.git"
BRANCH="booklibrary"
DEST_DIR="/home/ed/devops-static-web"

log() {
    local NIVEL="$1"
    local MENSAJE="$2"
    local FECHA
    FECHA=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$FECHA] [$NIVEL] $MENSAJE" >> "$LOG_FILE"
    echo "$MENSAJE"
}

clonar_repositorio(){
    export GIT_TERMINAL_PROMPT=0
    log "INFO" "Clonando el repositorio ${REPO_URL} "
    git clone --quiet --single-branch -b "$BRANCH" "$REPO_URL" "$DEST_DIR"
    log "INFO" "Repositorio clonado con exito"
    chown ed:ed "$DEST_DIR"
    chmod 755 "$DEST_DIR"
    log "INFO" "Asignando los permisos que van a ${DEST_DIR}"
}

estructura_inicial() {
    if [ -d "${RUTA_PROYECTO}/logs" ]; then
        log "INFO" "La carpeta logs existe"
        log "INFO" "No hacemos nada"
    else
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

acomodar_script(){
  log "INFO" "Buscando script a copiar  "
  dep=$(find /home -type f -name levantar_dependencias.sh)
  log "INFO" "Copiando script a destino  "
  cp "${dep}"  "${DEST_DIR}"
  log "INFO" "Ajustando permisos "
  chown -R ed:ed "${DEST_DIR}"
  chmod +x "${DEST_DIR}/levantar_dependencias.sh"
  log "INFO" "Script listo para hacer lo que corresponde. "
}

armar_entorno() {
  log "INFO" "Instalando dependencias y requerimientos"
  runuser -u ed -- bash -c 'cd "$1" && "./levantar_dependencias.sh"' _ "${DEST_DIR}"
  log "INFO" "Listo "
}

mover_conf_systemd(){
    log "INFO" "Buscando ruta absoluta al archivo de servicio "
    conf_syst=$(find /home/ -type f -name *.service)
    log "INFO" "Seteando destino del script anterior "
    dest_syst="/etc/systemd/system/"
    log "INFO" "Copiando archivo de servicio a destino "
    cp "$conf_syst" "$dest_syst"
    log "INFO" "Recargando demonio "
    systemctl daemon-reload
    log "INFO" "Haciendo funcional dicho servicio en systemd "
    systemctl enable --now booklibrary.service
    systemctl status booklibrary.service
}

configurar_nginx(){
	log "INFO" "Configurando nginx..."
	destcnginx="/etc/nginx/sites-enabled/"
	confnginx=$(find /home/ed -path '*/.git' -prune -o -type f -name "booklibrary" -print | head -n 1)	
	log "INFO" "Eliminando default...."
	rm -f "${destcnginx}default"
	log "INFO" "Copiando nuestra configuracion"
	cp "$confnginx" "$destcnginx"
	log "INFO" "Seteando permisos..."
	#	Doy permisos
	chmod 644 "$destcnginx"
	log "INFO" "Reiniciando nginx si todo esta ok..."
	if sudo nginx -t >/dev/null 2>&1; then
		sudo systemctl reload nginx
	else
		log "ERROR" "Problemas con la configuracion de nginx..."
		sudo nginx -t
		exit 1
	fi
	log "INFO" "Listo"
}

chequear_servicios(){
	SERVICIOS=("nginx" "booklibrary")
	log "INFO" "Iniciando chequeo de los servicios  "
	for SERVICIO in "${SERVICIOS[@]}"; do
		log "INFO" "Verificando que los servicios esten o no habilitados y activos...  "
		if ! systemctl is-enabled --quiet "$SERVICIO" || ! systemctl is-active --quiet "$SERVICIO"; then
			log "WARN" "Habilitando/Iniciando $SERVICIO...  "
			if systemctl enable --now "$SERVICIO" &>/dev/null; then
				log "INFO" "Habilitando/Iniciando $SERVICIO...  "
			else
				log "ERROR" "Error al Habilitar/Iniciar $SERVICIO...  "
			fi
		else
			log "INFO" "El $SERVICIO ya esta funcionando y habilitado...  "
		fi
	done
}
