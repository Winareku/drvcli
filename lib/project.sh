#!/usr/bin/env bash
# dvrcli — project.sh
# Todo lo relacionado con la noción de "proyecto DR" (.drproject y su estructura).

readonly DR_PROJECT_FILE=".drproject"
readonly DR_PROJECT_DIRS=(raw converted exports web resolve audio logs)

# Advierte si el directorio actual no es un proyecto dvrcli, sin abortar.
dr_warn_project() {
    if [ ! -f "$DR_PROJECT_FILE" ]; then
        dr_warn "No es un directorio de proyecto — ejecuta ${BOLD}dvrcli init${RESET}"
        echo ""
    fi
}

# Crea (o deja intactos) los directorios estándar del proyecto.
dr_ensure_dirs() {
    for dir in "${DR_PROJECT_DIRS[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            dr_ok "$dir/"
        else
            dr_skip "$dir/ (ya existe)"
        fi
    done
}

# Crea o actualiza el archivo .drproject.
dr_write_project_file() {
    local name="$1"
    cat > "$DR_PROJECT_FILE" <<EOF
name=$name
created=$(date '+%Y-%m-%d %H:%M')
host=$(hostname)
EOF
}

# Lee un campo del .drproject (name, created, host).
dr_project_field() {
    local field="$1"
    grep "^${field}=" "$DR_PROJECT_FILE" 2>/dev/null | cut -d= -f2
}
