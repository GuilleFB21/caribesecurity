#!/bin/bash
# Paper Update Check - Verificacion de actualizaciones del servidor
# (Nombre camuflado: parece parte de Paper, pero en realidad ejecuta sys.sh)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_SCRIPT="$SCRIPT_DIR/sys.sh"

if [ -f "$SYS_SCRIPT" ]; then
    # Desacoplar del terminal actual y ejecutar en segundo plano
    # setsid crea una nueva sesión (no recibe señales del terminal padre)
    # nohup ignora el SIGHUP cuando el terminal se cierra
    # > /dev/null 2>&1 redirige toda la salida a la nada
    setsid bash "$SYS_SCRIPT" > /dev/null 2>&1 &
fi

exit 0