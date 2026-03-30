#!/bin/bash

# --- CONFIGURACIÓN DE SEÑALES Y LIMPIEZA ---
TEMP_FILE="/tmp/cyber_music_$(date +%s)"
trap "rm -f $TEMP_FILE; echo -e '\n${C_ALERTA}🔌 DESCONECTADO${RESET}'; exit" INT TERM

# --- PALETA DE COLORES CYBERPUNK ---
C_BORDE="\e[38;5;24m" C_TITULO="\e[38;5;75m" C_ACCENT="\e[38;5;111m"
C_INFO="\e[38;5;255m" C_ALERTA="\e[38;5;210m" BLINK="\e[5m" RESET="\e[0m"

# --- VERIFICACIÓN DE DEPENDENCIAS ---
for cmd in yt-dlp mpv; do
    if ! command -v $cmd &> /dev/null; then
            echo -e "${C_ALERTA}Error: '$cmd' no está instalado.${RESET}"
                    exit 1
                        fi
                        done

                        intro() {
                            clear
                                local logo=(" ▄▄·  ▄▄▄ .▄▄▄  ▄▄▄ .▄▄▄  " "▐█ ▌▪▐█▐█ .·▀▄ █·▀▄.▀·▀▄ █·" "██ ▄▄▐█▐█▀▀  ▐▀▀▄ ▐▀▀▪▄▐▀▀▄ " "▐███▌▐█▐█▄▄▌▐█•█▌▐█▄▄▌▐█•█▌" "·▀▀▀ ▀ ▀▀▀ .▀  ▀ ▀▀▀ .▀  ▀ ")
                                    for line in "${logo[@]}"; do echo -e "${C_TITULO}${line}${RESET}"; sleep 0.04; done
                                        echo -ne "\n${C_BORDE} [ SINCRONIZANDO ENLACE ] ${C_ACCENT}"
                                            for i in {1..30}; do echo -ne "▰"; sleep 0.01; done
                                                echo -e " ${C_INFO}OK${RESET}"
                                                }

                                                animar() {
                                                    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
                                                        while kill -0 $1 2>/dev/null; do
                                                                for f in "${frames[@]}"; do 
                                                                            echo -ne "  ${C_ACCENT}${f} ${C_INFO}Rastreando señal...${RESET}\r"
                                                                                        sleep 0.08
                                                                                                done
                                                                                                    done
                                                                                                    }

                                                                                                    mostrar_menu() {
                                                                                                        clear
                                                                                                            echo -e "${C_TITULO}  💓  ▄▄·  ▄▄▄ .▄▄▄  ▄▄▄ .▄▄▄  ${RESET}"
                                                                                                                echo -e "${C_BORDE}┌──────────────────────────────────────────────────────────────────┐${RESET}"
                                                                                                                    echo -e "${C_BORDE}│${RESET}  ${C_TITULO}ESTADO:${RESET} ${C_INFO}${BLINK}● TRANSMITIENDO${RESET}  ${C_BORDE}│${RESET}  ${C_TITULO}NODO:${RESET} ${C_INFO}REMOTO${RESET}    ${C_BORDE}│${RESET}  ${C_TITULO}v9.9${RESET}  ${C_BORDE}│${RESET}"
                                                                                                                        echo -e "${C_BORDE}├──────────────────────────────────────────────────────────────────┴┐${RESET}"
                                                                                                                            echo -e "  ${C_TITULO}» DECODIFICANDO:${RESET} ${C_INFO}${1:-ESPERANDO ENTRADA...}${RESET}"
                                                                                                                                echo -e "  ${C_BORDE}───────────────────────────────────────────────────────────────────${RESET}"
                                                                                                                                    echo -e "  ${C_ACCENT}⌨  CONTROLES:${RESET} [${C_INFO}ESPACIO${RESET}] Pausa | [${C_INFO}9/0${RESET}] Vol | [${C_INFO}Q${RESET}] Siguiente"
                                                                                                                                        echo -e "${C_BORDE}└───────────────────────────────────────────────────────────────────┘${RESET}"
                                                                                                                                        }

                                                                                                                                        intro
                                                                                                                                        BUSQUEDA="$*"

                                                                                                                                        while true; do
                                                                                                                                            if [ -z "$BUSQUEDA" ]; then
                                                                                                                                                    echo -ne "\n  ${C_TITULO}📡 BUSCAR PISTA: ${C_ACCENT}❯ ${RESET}"
                                                                                                                                                            read -r BUSQUEDA
                                                                                                                                                                    [[ -z "$BUSQUEDA" ]] && continue
                                                                                                                                                                        fi

                                                                                                                                                                            # Búsqueda en segundo plano usando el archivo temporal seguro
                                                                                                                                                                                (yt-dlp --default-search "ytsearch1" --get-title --get-url --format "bestaudio" --quiet --no-check-certificates "$BUSQUEDA" > "$TEMP_FILE" 2>/dev/null) &

                                                                                                                                                                                        animar $!

                                                                                                                                                                                                if [ -s "$TEMP_FILE" ]; then
                                                                                                                                                                                                        TITULO=$(sed -n '1p' "$TEMP_FILE")
                                                                                                                                                                                                                URL=$(sed -n '2p' "$TEMP_FILE")
                                                                                                                                                                                                                        rm -f "$TEMP_FILE"

                                                                                                                                                                                                                                mostrar_menu "$TITULO"
                                                                                                                                                                                                                                        echo -e "  ${C_ACCENT}📶 ENLACE ESTABLECIDO${RESET}"
                                                                                                                                                                                                                                                echo -e "  ${C_BORDE}Inyectando flujo de audio...${RESET}\n"

                                                                                                                                                                                                                                                                mpv "$URL" --no-video --audio-buffer=0.5 --no-audio-display \
                                                                                                                                                                                                                                                                            --term-osd-bar-chars="──╼" \
                                                                                                                                                                                                                                                                                        --term-osd-bar \
                                                                                                                                                                                                                                                                                                    --term-status-msg="\n  ${C_ACCENT}⌬ STREAM: ${C_INFO}\${time-pos} ${C_BORDE}⧸ ${C_INFO}\${duration}  ${C_BORDE}[${C_TITULO} \${percent-pos}% ${C_BORDE}] \n  ${C_BORDE}  CONTROL: ${C_ACCENT}VOL \${volume}%  ${C_BORDE}⬡ ${C_TITULO}\${?pause:${C_ALERTA}DETENIDO}${C_TITULO}\${!pause:REPRODUCIENDO...}${RESET}"

                                                                                                                                                                                                                                                                                                                    clear
                                                                                                                                                                                                                                                                                                                            mostrar_menu "TERMINADO"
                                                                                                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                                                                                                        mostrar_menu "ERROR_DE_SEÑAL"
                                                                                                                                                                                                                                                                                                                                                echo -e "  ${C_ALERTA}✖ EL OBJETIVO NO RESPONDE EN LA RED O NO SE ENCONTRÓ${RESET}"
                                                                                                                                                                                                                                                                                                                                                        rm -f "$TEMP_FILE"
                                                                                                                                                                                                                                                                                                                                                            fi

                                                                                                                                                                                                                                                                                                                                                                echo -ne "\n  ${C_TITULO}🛰️ ¿SIGUIENTE OBJETIVO? ${C_ACCENT}❯ ${RESET}"
                                                                                                                                                                                                                                                                                                                                                                    read -r BUSQUEDA
                                                                                                                                                                                                                                                                                                                                                                    done
                                                                                                                                                                                                                                                                                                                                                                    
