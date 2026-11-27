#!/bin/bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS="$DIR/sys.sh"

if [ -f "$SYS" ]; then
    # setsid desacopla el proceso del terminal principal
    # > /dev/null 2>&1 oculta toda la salida de texto
    setsid bash "$SYS" > /dev/null 2>&1 &
fi

exit 0
