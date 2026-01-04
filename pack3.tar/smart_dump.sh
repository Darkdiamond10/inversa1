#!/bin/bash

# Colores para que se vea bonito
VERDE='\033[1;32m'
ROJO='\033[1;31m'
AMARILLO='\033[1;33m'
FIN='\033[0m'

echo -e "${AMARILLO}============================================${FIN}"
echo -e "${VERDE}   SMART DUMPER ADM - MOD CHUMOGH   ${FIN}"
echo -e "${AMARILLO}============================================${FIN}"

# 1. Función de desencriptado (La misma del original)
cryptic_transform() {
    local original_text="$1"
    local transformed_text=''
    local text_length=$(expr length "$original_text")
    for ((i=1; i<=$text_length; i++)); do
        local current_char=$(echo "$original_text" | cut -b $i)
        case $current_char in
            ".") current_char="x" ;; "x") current_char="." ;;
            "5") current_char="s" ;; "s") current_char="5" ;;
            "1") current_char="@" ;; "@") current_char="1" ;;
            "2") current_char="?" ;; "?") current_char="2" ;;
            "4") current_char="0" ;; "0") current_char="4" ;;
            "/") current_char="K" ;; "K") current_char="/" ;;
        esac
        transformed_text+="$current_char"
    done
    echo "$transformed_text" | rev
}

# 2. Pedir la Key
echo -ne "Pega tu Key aquí: "
read clean_input

if [ -z "$clean_input" ]; then
    echo -e "${ROJO}Error: No ingresaste ninguna Key.${FIN}"
    exit 1
fi

# 3. Extraer IP y Token
uncryp="$(cryptic_transform "$clean_input")"
IP_SERVER=$(echo "$uncryp" | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}')
TOKEN=$(echo "$uncryp" | cut -d '/' -f2)

if [[ -z "$IP_SERVER" || -z "$TOKEN" ]]; then
    echo -e "${ROJO}Error: La Key no tiene el formato correcto.${FIN}"
    exit 1
fi

echo -e "${VERDE}>> Key Decodificada.${FIN}"
echo -e "   IP Servidor: $IP_SERVER"
echo -e "   Carpeta (Token): $TOKEN"

# Crear carpeta para guardar todo
CARPETA="Descarga_$(date +%s)"
mkdir -p "$CARPETA"
cd "$CARPETA"

# 4. PASO CRÍTICO: Engañar al validador (Puerto 8888) para obtener la LISTA
echo -e "\n${AMARILLO}>> Contactando al Validador (Puerto 8888)...${FIN}"

# Generamos datos falsos para parecer una instalación real de Ubuntu
MI_IP=$(curl -s ifconfig.me)
SISTEMA="Ubuntu-20.04"
UUID_FAKE=$(cat /proc/sys/kernel/random/uuid)

# Construimos la URL de validación exacta
# Estructura: http://IP:8888/TOKEN/-SPVweN/TU_IP/SISTEMA/UUID
URL_VALIDACION="http://${IP_SERVER}:8888/${TOKEN}/-SPVweN/${MI_IP}/${SISTEMA}/${UUID_FAKE}"

# Intentamos descargar la lista
wget -q -O lista-arq "$URL_VALIDACION"

# Verificamos si bajó la lista
if [[ ! -s "lista-arq" ]] || grep -q "Error" "lista-arq"; then
    echo -e "${ROJO}FALLO CRÍTICO:${FIN} La Key está muerta o el servidor 8888 rechazó la conexión."
    echo "No se puede obtener la lista de archivos automáticamente."
    exit 1
fi

echo -e "${VERDE}¡ÉXITO! Lista de archivos (lista-arq) obtenida.${FIN}"
NUM_ARCHIVOS=$(wc -l < lista-arq)
echo -e "El servidor indica que hay ${AMARILLO}$NUM_ARCHIVOS archivos${FIN} para descargar."

# 5. PASO FINAL: Bucle de descarga directa (Puerto 81)
echo -e "\n${AMARILLO}>> Iniciando descarga masiva desde Puerto 81...${FIN}"

while IFS= read -r archivo; do
    # Limpiamos el nombre del archivo (quitamos espacios o retornos de carro \r)
    archivo=$(echo "$archivo" | tr -d '\r' | tr -d ' ')
    
    if [ ! -z "$archivo" ]; then
        echo -ne "Descargando: ${AMARILLO}$archivo${FIN} ... "
        
        # Descarga directa sin validación
        wget -q -T 5 -t 3 "http://$IP_SERVER:81/$TOKEN/$archivo"
        
        if [ $? -eq 0 ]; then
            echo -e "${VERDE}OK${FIN}"
            # Opcional: Dar permisos de ejecución de una vez
            chmod +x "$archivo" 2>/dev/null
        else
            echo -e "${ROJO}ERROR (404)${FIN}"
        fi
    fi
done < lista-arq

echo -e "\n${VERDE}============================================${FIN}"
echo -e "   PROCESO TERMINADO"
echo -e "   Todos los archivos están en la carpeta: $CARPETA"
echo -e "${VERDE}============================================${FIN}"
