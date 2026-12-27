#!/bin/bash
#	Importamos el archivo con las funciones
. /home/ed/BADAFBLNG/scripts/funciones.sh





if [ -d "${RUTA_PROYECTO}/logs" ]; then
        #	Instalamos paqueteria 
	instalar_paqueteria 
else
	# 	Ya se que esto es muy repetitivo, pero me parece mejor por ahi
	estructura_inicial
fi
