#!/usr/bin/env bash
# dvrcli — commands.sh
# Un cmd_* por subcomando. Cada función reproduce el comportamiento
# del script original equivalente (drinit, drcheck, drimport, drweb).

# ── init ─────────────────────────────────────────────────────
cmd_init() {
    local project_name="${1:-$(basename "$PWD")}"

    dr_header "Init"

    dr_ensure_dirs
    dr_write_project_file "$project_name"

    dr_log "Proyecto inicializado: $project_name"

    echo ""
    dr_divider
    echo -e "  Proyecto: ${BOLD}$project_name${RESET}"
    echo -e "  Directorio: ${DIM}$PWD${RESET}"
    echo ""
    echo -e "  Próximo paso: copia tu material a ${BOLD}raw/${RESET} y ejecuta ${BOLD}dvrcli import${RESET}"
    echo ""
}

# ── check ────────────────────────────────────────────────────
cmd_check() {
    dr_header "Check"

    echo -e "${BOLD}Sistema${RESET}"

    if command -v ffmpeg >/dev/null 2>&1; then
        local version
        version=$(ffmpeg -version 2>&1 | head -1 | awk '{print $3}')
        dr_ok "ffmpeg $version"
    else
        dr_fail "ffmpeg no encontrado"
        echo ""
        echo -e "  Instala con: ${BOLD}sudo pacman -S ffmpeg${RESET}"
        exit 1
    fi

    echo ""
    echo -e "${BOLD}Comandos DVRCLI${RESET}"

    if command -v dvrcli >/dev/null 2>&1; then
        for sub in init check import web; do
            dr_ok "dvrcli $sub"
        done
    else
        dr_fail "dvrcli no encontrado en PATH"
    fi

    echo ""
    echo -e "${BOLD}Encoders de video${RESET}"

    local -A enc_labels=(
        ["dnxhd"]="DNxHD/DNxHR (dvrcli import)"
        ["libx264"]="H.264 (dvrcli web)"
        ["libx265"]="H.265"
    )

    for enc in dnxhd libx264 libx265; do
        local label="${enc_labels[$enc]}"
        if ffmpeg -encoders 2>/dev/null | grep -q " $enc "; then
            dr_ok "$enc — $label"
        else
            dr_warn "$enc no disponible — $label"
        fi
    done

    echo ""
    echo -e "${BOLD}Encoders de audio${RESET}"

    for enc in aac pcm_s16le; do
        if ffmpeg -encoders 2>/dev/null | grep -q " $enc "; then
            dr_ok "$enc"
        else
            dr_warn "$enc no disponible"
        fi
    done

    echo ""
    echo -e "${BOLD}Proyecto actual${RESET}"

    if [ -f "$DR_PROJECT_FILE" ]; then
        dr_ok "Proyecto: $(dr_project_field name)"
        dr_info "Creado: $(dr_project_field created)"
        dr_info "Directorio: $PWD"
    else
        dr_warn "No es un directorio de proyecto — ejecuta ${BOLD}dvrcli init${RESET}"
    fi

    echo ""
}

# ── import ───────────────────────────────────────────────────
cmd_import() {
    local raw_dir="./raw"
    local output_dir="./converted"

    dr_header "Import"
    dr_warn_project
    dr_require_ffmpeg

    mkdir -p "$raw_dir" "$output_dir"

    echo -e "${BOLD}Calidad de conversión:${RESET}"
    echo -e "  [1] Alta   — DNxHD 185x  (máxima calidad, archivos grandes)"
    echo -e "  [2] Media  — DNxHD 115   (equilibrio tamaño/calidad)"
    echo -e "  [3] Rápida — DNxHD 36    (borrador, archivos pequeños)"
    echo ""
    read -rp "  Selecciona [1/2/3]: " choice

    local profile label
    case "$choice" in
        2) profile="dnxhr_sq"; label="DNxHR SQ (Standard Quality)" ;;
        3) profile="dnxhr_lb"; label="DNxHR LB (Low Bandwidth)"    ;;
        *) profile="dnxhr_hq"; label="DNxHR HQ (High Quality)"     ;;
    esac

    echo ""
    dr_info "Perfil: $label"
    echo ""

    shopt -s nullglob
    mapfile -t all_files < <(find "$raw_dir" -maxdepth 1 -type f | sort)

    local files=()
    for f in "${all_files[@]}"; do
        if ffprobe -v error \
            -select_streams v:0 \
            -show_entries stream=codec_name \
            -of default=noprint_wrappers=1:nokey=1 \
            "$f" 2>/dev/null | grep -q .; then
            files+=("$f")
        fi
    done

    local total=${#files[@]}

    if [ "$total" -eq 0 ]; then
        dr_warn "No hay archivos de video en ${BOLD}$raw_dir/${RESET}"
        echo ""
        return 0
    fi

    echo -e "  ${DIM}$total archivo(s) de video encontrado(s)${RESET}"
    echo ""

    local converted=0 skipped=0 failed=0
    local start_total end_total
    start_total=$(date +%s)

    for i in "${!files[@]}"; do
        local input="${files[$i]}"
        local filename name output num
        filename="$(basename "$input")"
        name="${filename%.*}"
        output="$output_dir/${name}.mov"
        num=$((i + 1))

        echo -e "${BOLD}[$num/$total]${RESET} $filename"

        if [ -f "$output" ]; then
            dr_skip "Saltando — ya existe en converted/"
            echo ""
            ((skipped++)) || true
            continue
        fi

        local start end elapsed size resolution
        start=$(date +%s)

        _dvrcli_import_convert() {
            local scale_filter="$1"
            local extra_args=()
            [ -n "$scale_filter" ] && extra_args=(-vf "$scale_filter")

            ffmpeg \
                -hide_banner \
                -loglevel warning \
                -i "$input" \
                "${extra_args[@]}" \
                -c:v dnxhd \
                -profile:v "$profile" \
                -pix_fmt yuv422p \
                -c:a pcm_s16le \
                "$output"
        }

        if _dvrcli_import_convert ""; then
            resolution="nativa"
        elif _dvrcli_import_convert "scale=1920:1080"; then
            dr_warn "Resolución original no compatible — convertido a 1080p"
            resolution="1080p"
        else
            dr_fail "Error en la conversión"
            dr_log "FAIL $filename"
            rm -f "$output"
            ((failed++)) || true
            echo ""
            continue
        fi

        end=$(date +%s)
        elapsed=$(dr_elapsed $((end - start)))
        size=$(du -sh "$output" | cut -f1)
        dr_ok "Listo — $size en $elapsed ($resolution)"
        dr_log "OK $filename → $(basename "$output") [$label, $resolution, $size, $elapsed]"
        ((converted++)) || true

        echo ""
    done

    end_total=$(date +%s)
    local total_elapsed
    total_elapsed=$(dr_elapsed $((end_total - start_total)))

    dr_divider
    echo -e "  ${BOLD}Resumen${RESET}"
    [ "$converted" -gt 0 ] && dr_ok "Convertidos:  $converted"
    [ "$skipped"   -gt 0 ] && dr_skip "Saltados:    $skipped"
    [ "$failed"    -gt 0 ] && dr_fail "Errores:      $failed"
    echo -e "  ${DIM}Tiempo total: $total_elapsed${RESET}"
    echo ""

    [ "$failed" -gt 0 ] && return 1 || return 0
}

# ── web ──────────────────────────────────────────────────────
cmd_web() {
    local export_dir="./exports"
    local web_dir="./web"

    dr_header "Web Export"
    dr_warn_project
    dr_require_ffmpeg

    mkdir -p "$export_dir" "$web_dir"

    echo -e "${BOLD}Calidad de exportación:${RESET}"
    echo -e "  [1] Alta   — CRF 18, preset slow,   AAC 320k"
    echo -e "  [2] Media  — CRF 20, preset medium, AAC 192k"
    echo -e "  [3] Rápida — CRF 23, preset fast,   AAC 128k"
    echo ""
    read -rp "  Selecciona [1/2/3]: " choice

    local crf preset abitrate label
    case "$choice" in
        2) crf=20; preset="medium"; abitrate="192k"; label="Media"  ;;
        3) crf=23; preset="fast";   abitrate="128k"; label="Rápida" ;;
        *) crf=18; preset="slow";   abitrate="320k"; label="Alta"   ;;
    esac

    echo ""
    dr_info "Calidad: $label"
    echo ""

    shopt -s nullglob
    mapfile -t files < <(find "$export_dir" -maxdepth 1 -type f | sort)
    local total=${#files[@]}

    if [ "$total" -eq 0 ]; then
        dr_warn "No hay archivos en ${BOLD}$export_dir/${RESET}"
        echo ""
        return 0
    fi

    echo -e "  ${DIM}$total archivo(s) encontrado(s)${RESET}"
    echo ""

    local exported=0 skipped=0 failed=0
    local start_total end_total
    start_total=$(date +%s)

    for i in "${!files[@]}"; do
        local input="${files[$i]}"
        local filename name output num
        filename="$(basename "$input")"
        name="${filename%.*}"
        output="$web_dir/${name}_web.mp4"
        num=$((i + 1))

        echo -e "${BOLD}[$num/$total]${RESET} $filename"

        if [ -f "$output" ]; then
            dr_skip "Saltando — ya existe en web/"
            echo ""
            ((skipped++)) || true
            continue
        fi

        local start end elapsed size
        start=$(date +%s)

        if ffmpeg \
            -hide_banner \
            -loglevel warning \
            -i "$input" \
            -c:v libx264 \
            -preset "$preset" \
            -crf "$crf" \
            -pix_fmt yuv420p \
            -c:a aac \
            -b:a "$abitrate" \
            "$output"; then

            end=$(date +%s)
            elapsed=$(dr_elapsed $((end - start)))
            size=$(du -sh "$output" | cut -f1)
            dr_ok "Listo — $size en $elapsed"
            dr_log "OK $filename → $(basename "$output") [$label, $size, $elapsed]"
            ((exported++)) || true
        else
            dr_fail "Error en la conversión"
            dr_log "FAIL $filename"
            rm -f "$output"
            ((failed++)) || true
        fi

        echo ""
    done

    end_total=$(date +%s)
    local total_elapsed
    total_elapsed=$(dr_elapsed $((end_total - start_total)))

    dr_divider
    echo -e "  ${BOLD}Resumen${RESET}"
    [ "$exported" -gt 0 ] && dr_ok "Exportados:  $exported"
    [ "$skipped"  -gt 0 ] && dr_skip "Saltados:    $skipped"
    [ "$failed"   -gt 0 ] && dr_fail "Errores:      $failed"
    echo -e "  ${DIM}Tiempo total: $total_elapsed${RESET}"
    echo ""

    [ "$failed" -gt 0 ] && return 1 || return 0
}
