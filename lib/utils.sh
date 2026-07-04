#!/usr/bin/env bash
# dvrcli — utils.sh
# Helpers de presentación (colores, mensajes) y utilidades generales.
# No debe contener lógica específica de ningún subcomando.

# ── Colores ──────────────────────────────────────────────────
if [ -t 1 ]; then
    readonly BOLD="\033[1m"
    readonly DIM="\033[2m"
    readonly RED="\033[31m"
    readonly GREEN="\033[32m"
    readonly YELLOW="\033[33m"
    readonly BLUE="\033[34m"
    readonly CYAN="\033[36m"
    readonly RESET="\033[0m"
else
    readonly BOLD="" DIM="" RED="" GREEN="" YELLOW="" BLUE="" CYAN="" RESET=""
fi

# ── Mensajes ─────────────────────────────────────────────────
dr_header() {
    local title="$1"
    echo ""
    echo -e "${BOLD}${CYAN}══ DVRCLI · ${title} ══${RESET}"
    echo ""
}

dr_divider() {
    echo -e "${DIM}────────────────────────────────────────${RESET}"
}

dr_ok()   { echo -e "  ${GREEN}✔${RESET} $1"; }
dr_fail() { echo -e "  ${RED}✖${RESET} $1"; }
dr_warn() { echo -e "  ${YELLOW}⚠${RESET} $1"; }
dr_skip() { echo -e "  ${DIM}↷${RESET} ${DIM}$1${RESET}"; }
dr_info() { echo -e "  ${BLUE}ℹ${RESET} $1"; }

# ── Logging de proyecto ──────────────────────────────────────
# Anexa una línea con timestamp a logs/dvrcli.log dentro del proyecto actual.
dr_log() {
    local msg="$1"
    mkdir -p "./logs"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $msg" >> "./logs/dvrcli.log"
}

# ── Tiempo ───────────────────────────────────────────────────
# Convierte segundos a formato mm:ss.
dr_elapsed() {
    local seconds="$1"
    printf '%02d:%02d' $((seconds / 60)) $((seconds % 60))
}

# ── Requisitos ───────────────────────────────────────────────
dr_require_ffmpeg() {
    if ! command -v ffmpeg >/dev/null 2>&1; then
        dr_fail "ffmpeg no encontrado"
        echo ""
        echo -e "  Instala con: ${BOLD}sudo pacman -S ffmpeg${RESET}"
        exit 1
    fi
}
