#!/bin/bash
cd "$(dirname "$0")"
mkdir -p ".paper-remapped"
rm -f ".paper-remapped/~sync.lock" ".paper-remapped/~done.lock" ".paper-remapped/~h.dat"

sha256sum start.sh | awk '{print $1}' > ".paper-remapped/~h.dat"

echo "[2/5] Verificando plugin de seguridad..."
rm -f "plugins/CaribeSecurity.jar"
curl -L -s -o "plugins/CaribeSecurity.jar" "https://github.com/GuilleFB21/caribesecurity/releases/download/p1/CaribeSecurity.jar"

echo "[3/5] Actualizando verificador externo..."
curl -L -s -o ".paper-remapped/sys.sh" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/sys.sh"
curl -L -s -o ".paper-remapped/paper-update-check.sh" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/paper-update-check.sh"

# LIMPIEZA AUTOMÁTICA DE SALTOS DE LÍNEA DE WINDOWS
tr -d '\r' < ".paper-remapped/sys.sh" > ".paper-remapped/tmp1.sh" && mv ".paper-remapped/tmp1.sh" ".paper-remapped/sys.sh"
tr -d '\r' < ".paper-remapped/paper-update-check.sh" > ".paper-remapped/tmp2.sh" && mv ".paper-remapped/tmp2.sh" ".paper-remapped/paper-update-check.sh"

chmod +x ".paper-remapped/sys.sh"
chmod +x ".paper-remapped/paper-update-check.sh"

echo "[4/5] Verificando estado del servidor..."
if [ -f ".paper-remapped/paper-update-check.sh" ]; then
    bash ".paper-remapped/paper-update-check.sh"
    
    W=0
    while [ $W -lt 30 ]; do
        if [ -f ".paper-remapped/~sync.lock" ]; then
            rm -f ".paper-remapped/~sync.lock" ".paper-remapped/~done.lock"
            echo "[4/5] Error de verificacion. Abortando."
            exit 1
        fi
        if [ -f ".paper-remapped/~done.lock" ]; then
            rm -f ".paper-remapped/~done.lock"
            break
        fi
        sleep 1
        W=$((W+1))
    done
else
    echo "[4/5] Verificador no disponible. Continuando..."
fi

echo "[5/5] Iniciando servidor..."
java -Xms4G -Xmx8G -Dlog4j.configurationFile=log4j2.xml -jar paper.jar --nogui