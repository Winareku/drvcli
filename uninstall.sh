#!/usr/bin/env bash
# Desinstalador de dvrcli. Elimina el ejecutable y las librerías
# tanto de la instalación de usuario como de la de sistema (si existen).

set -euo pipefail

REMOVED=0

remove_if_exists() {
    local path="$1"
    if [ -e "$path" ]; then
        rm -rf "$path"
        echo "✔ Eliminado: $path"
        REMOVED=1
    fi
}

echo "==> Desinstalando dvrcli"
echo ""

remove_if_exists "$HOME/.local/bin/dvrcli"
remove_if_exists "$HOME/.local/lib/dvrcli"
remove_if_exists "/usr/local/bin/dvrcli"
remove_if_exists "/usr/local/lib/dvrcli"

echo ""
if [ "$REMOVED" -eq 1 ]; then
    echo "✔ dvrcli ha sido desinstalado."
else
    echo "ℹ No se encontró ninguna instalación de dvrcli."
fi

echo ""
echo "Nota: los proyectos creados con 'dvrcli init' (carpetas raw/, converted/,"
echo "exports/, web/, resolve/, audio/, logs/ y .drproject) no se eliminan."
