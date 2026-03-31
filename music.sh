#!/data/data/com.termux/files/usr/bin/bash 2>/dev/null || true
#!/bin/bash

# ===============================
# CYBER MUSIC v15 (UNIVERSAL)
# Linux / WSL / Termux
# ===============================

TEMP_FILE="/tmp/cyber_music_$$"
DOWNLOAD_FILE="${TMPDIR:-/tmp}/cyber_cache_$$.mp3"

cleanup() {
    rm -f "$TEMP_FILE" "$DOWNLOAD_FILE"
    echo -e '\n🔌 DESCONECTADO'
    exit
}
trap cleanup INT TERM

# --- COLORES ---
C_BORDE="\e[38;5;24m"
C_TITULO="\e[38;5;75m"
C_ACCENT="\e[38;5;111m"
C_INFO="\e[38;5;255m"
C_ALERTA="\e[38;5;210m"
C_OK="\e[38;5;114m"
RESET="\e[0m"

# --- DETECTAR ENTORNO ---
detectar_entorno() {
    if [ -d "/data/data/com.termux" ]; then
        ENTORNO="termux"
    elif grep -qi microsoft /proc/version 2>/dev/null; then
        ENTORNO="wsl"
    else
        ENTORNO="linux"
    fi
}

detectar_entorno

# --- AUDIO OUTPUT ---
MPV_CMD="mpv"

detectar_audio_output() {
    case "$ENTORNO" in
        termux)
            MPV_AO="opensles"
            ;;
        wsl)
            if [ -x "/mnt/c/Program Files/MPV Player/mpv.exe" ]; then
                MPV_CMD="/mnt/c/Program Files/MPV Player/mpv.exe"
            fi
            MPV_AO="sdl"
            ;;
        linux)
            if command -v pipewire &>/dev/null && pipewire --version &>/dev/null 2>&1; then
                MPV_AO="pipewire"
            elif command -v pactl &>/dev/null && pactl info &>/dev/null 2>&1; then
                MPV_AO="pulse"
            elif command -v aplay &>/dev/null; then
                MPV_AO="alsa"
            else
                MPV_AO=""
            fi
            ;;
    esac
}

detectar_audio_output

# --- DEPENDENCIAS ---
check_deps() {
    local missing=()
    if ! command -v yt-dlp &>/dev/null; then
        missing+=("yt-dlp")
    fi
    if ! command -v mpv &>/dev/null && [ ! -x "/mnt/c/Program Files/MPV Player/mpv.exe" ]; then
        missing+=("mpv")
    fi

    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${C_ALERTA}Faltan dependencias: ${missing[*]}${RESET}"
        case "$ENTORNO" in
            termux)
                echo -e "${C_INFO}Instala con: pkg install ${missing[*]}${RESET}"
                ;;
            linux|wsl)
                echo -e "${C_INFO}Instala con: sudo apt install ${missing[*]}${RESET}"
                echo -e "${C_INFO}En Arch: sudo pacman -S ${missing[*]}${RESET}"
                ;;
        esac
        exit 1
    fi
}

check_deps

# --- CONSTRUIR ARGS DE YT-DLP ---
build_ytdlp_args() {
    YTDLP_EXTRA_ARGS=()
    if command -v node &>/dev/null; then
        YTDLP_EXTRA_ARGS+=(--js-runtimes node)
    fi
    YTDLP_EXTRA_ARGS+=(--remote-components ejs:github)
    YTDLP_EXTRA_ARGS+=(--extractor-args "youtube:player_client=web,web_embedded")
}

build_ytdlp_args

# --- CONSTRUIR ARGS DE MPV ---
build_mpv_args() {
    MPV_ARGS=(--no-video --volume=100)
    if [ "$MPV_CMD" = "mpv" ]; then
        if [ -n "$MPV_AO" ]; then
            MPV_ARGS+=(--ao="$MPV_AO")
        fi
        if [ "$ENTORNO" = "wsl" ]; then
            MPV_ARGS+=(--audio-buffer=10.0 --demuxer-max-bytes=50MiB --demuxer-readahead-secs=30)
            MPV_ARGS+=(--audio-format=s16)
        fi
    fi
}

build_mpv_args

# --- FUNCIONES ---

mostrar_menu() {
    clear
    echo -e "${C_TITULO}💓 CYBER MUSIC${RESET} ${C_BORDE}[$ENTORNO]${RESET}"
    echo -e "${C_BORDE}────────────────────────────────────────${RESET}"
    echo -e "${C_INFO}TEMA:${RESET} $1"
    echo -e "${C_BORDE}────────────────────────────────────────${RESET}"
    echo -e "${C_INFO}⌨ CONTROLES:${RESET} [ESPACIO] Pausa | [9/0] Vol | [Q] Salir"
    echo -e "${C_BORDE}────────────────────────────────────────${RESET}"
}

buscar_audio() {
    local query="$1"

    yt-dlp \
        --default-search "ytsearch1" \
        --get-title \
        --get-url \
        --quiet \
        "${YTDLP_EXTRA_ARGS[@]}" \
        -f "bestaudio[acodec=opus]/bestaudio[acodec=aac]/bestaudio" \
        "$query" > "$TEMP_FILE" 2>/dev/null
}

play_stream() {
    local url="$1"

    "$MPV_CMD" "$url" \
        "${MPV_ARGS[@]}" \
        --cache=yes \
        --cache-secs=120
}

download_and_play() {
    local query="$1"

    echo -e "${C_OK}⬇ Descargando audio...${RESET}"

    yt-dlp \
        "${YTDLP_EXTRA_ARGS[@]}" \
        -f "bestaudio[acodec=opus]/bestaudio[acodec=aac]/bestaudio" \
        -x \
        --audio-format mp3 \
        --audio-quality 0 \
        -o "$DOWNLOAD_FILE" \
        --progress \
        "ytsearch1:$query" 2>&1 | grep -E '^\[download\]'

    if [ -f "$DOWNLOAD_FILE" ]; then
        echo -e "${C_OK}▶ Reproduciendo...${RESET}"
        if [ "$MPV_CMD" != "mpv" ]; then
            # mpv.exe necesita ruta Windows
            local winpath
            winpath=$(wslpath -w "$DOWNLOAD_FILE")
            "$MPV_CMD" "$winpath" "${MPV_ARGS[@]}"
        else
            "$MPV_CMD" "$DOWNLOAD_FILE" "${MPV_ARGS[@]}"
        fi
        rm -f "$DOWNLOAD_FILE"
    else
        echo -e "${C_ALERTA}No se pudo obtener audio.${RESET}"
    fi
}

# ===============================
# MAIN LOOP
# ===============================

echo -e "${C_OK}Entorno detectado: $ENTORNO | Audio: ${MPV_AO:-auto}${RESET}"

BUSQUEDA="$*"

while true; do

    if [ -z "$BUSQUEDA" ]; then
        echo -ne "\n${C_TITULO}📡 BUSCAR: ${C_ACCENT}❯ ${RESET}"
        read -r BUSQUEDA
        [ -z "$BUSQUEDA" ] && continue
    fi

    mostrar_menu "$BUSQUEDA"
    echo -e "${C_INFO}Buscando...${RESET}"

    buscar_audio "$BUSQUEDA"

    if [ -s "$TEMP_FILE" ]; then
        TITULO=$(sed -n '1p' "$TEMP_FILE")
        URL=$(sed -n '2p' "$TEMP_FILE")
        rm -f "$TEMP_FILE"

        mostrar_menu "$TITULO"
        echo -e "${C_OK}▶ Reproduciendo...${RESET}"

        if ! play_stream "$URL"; then
            download_and_play "$BUSQUEDA"
        fi
    else
        mostrar_menu "ERROR"
        echo -e "${C_ALERTA}No se pudo obtener stream.${RESET}"
        download_and_play "$BUSQUEDA"
    fi

    BUSQUEDA=""
    echo -ne "\n${C_TITULO}🛰️ SIGUIENTE: ${C_ACCENT}❯ ${RESET}"
    read -r BUSQUEDA

done
