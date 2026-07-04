#!/usr/bin/env bash
# Instalador de dvrcli.
# Instala en /usr/local si se ejecuta como root, o en ~/.local si no.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

if [ "$(id -u)" -eq 0 ]; then
    BIN_DIR="/usr/local/bin"
    LIB_DIR="/usr/local/lib/dvrcli"
else
    BIN_DIR="$HOME/.local/bin"
    LIB_DIR="$HOME/.local/lib/dvrcli"
fi

echo "==> Instalando dvrcli"
echo "    Ejecutable: $BIN_DIR/dvrcli"
echo "    Librerías:  $LIB_DIR"
echo ""

mkdir -p "$BIN_DIR" "$LIB_DIR"

cp "$SCRIPT_DIR/bin/dvrcli" "$BIN_DIR/dvrcli"
chmod +x "$BIN_DIR/dvrcli"

cp "$SCRIPT_DIR"/lib/*.sh "$LIB_DIR/"

echo "✔ Archivos copiados."

# ── Verificar PATH ───────────────────────────────────────────
case ":$PATH:" in
    *":$BIN_DIR:"*)
        echo "✔ $BIN_DIR ya está en tu PATH."
        ;;
    *)
        echo "⚠ $BIN_DIR no está en tu PATH."
        echo ""
        echo "  Agrega esta línea a tu ~/.bashrc o ~/.zshrc:"
        echo ""
        echo "    export PATH=\"$BIN_DIR:\$PATH\""
        echo ""
        ;;
esac

echo ""
echo "✔ Instalación completa. Ejecuta 'dvrcli' para comenzar."
