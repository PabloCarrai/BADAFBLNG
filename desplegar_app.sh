#!/bin/bash
#	Importamos el archivo con las funciones
. /home/ed/BADAFBLNG/scripts/funciones.sh

if [[ "$EUID" -eq 0 ]]; then
	if [ -d "${RUTA_PROYECTO}/logs" ]; then
		instalar_paqueteria
		clonar_repositorio
		acomodar_script
		armar_entorno
		mover_conf_systemd
		configurar_nginx
		chequear_servicios
	else
		# Ya se que esto es muy repetitivo, pero me parece mejor por ahi
		estructura_inicial
	fi
else
	echo "ERROR Necesitamos permisos de sudo "
	exit 1
fi

