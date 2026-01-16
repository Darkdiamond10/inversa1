#By @ChumoGH|Plus

# Modified for local integration - Removed Auth Checks

SCPdir="/etc/adm-lite"
[[ -e /bin/ejecutar/IPcgh ]] && _IP=$(cat < /bin/ejecutar/IPcgh) || _IP=$(curl -fsSL ifconfig.me)

### 🛠️ FUNCIONES AUXILIARES
_msg() { echo -e "${CYAN}[INFO]${NC} $*"; }
_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
_err() { echo -e "${RED}[ERROR]${NC} $*"; }
_ok() { echo -e "${GREEN}[OK]${NC} $*"; }

front_file_local='/bin/ejecutar/msg'
if [[ -f "$front_file_local" ]]; then
    source ${front_file_local}
fi

command_exists() { command -v "$1" >/dev/null 2>&1; }

fun_add_name_dom(){
    rm -f /bin/ejecutar/.admcgh_welcomed
    clear&&clear
    msg -bar3
    read -t 20 -p " Nombre del servidor (máx 10 caracteres, ENTER para omitir): " -e -i "" name
    if [[ -n "$name" ]]; then
        name="${name:0:10}"
        echo "$name" > /etc/adm-lite/name
        echo "$name" > /root/name
        chmod 644 /etc/adm-lite/name
        command -v figlet >/dev/null && figlet "$name"
    else
        echo " ${aLerT} Sin nombre asignado"
    fi
    clear&&clear
    msg -bar3
    print_center -ama " AGREGA UN DOMINIO A TU SERVIDOR \n( OPCIONAL ) "
    msg -bar3
    echo -e " ${ceLL} Dominio (ENTER para usar IP) "
    echo -ne "\033[1;97m Domain \033[0m" && read -t 20 -p ":" -e -i "${IP}" name
    echo "${dom:-$_IP}" > /dominio.txt
    chmod 644 /dominio.txt
    [[ -n "$dom" ]] && echo " ${CHeko} Dominio $dom registrado" || echo " ${CHeko} Usando IP $_IP como dominio"
    msg -bar3
    echo -e "\033[1;32mConfiguración completada!\033[0m"
    msg -bar3
    sleep 2s
    clear&&clear
}

setup_cron() {
    if command_exists systemctl; then
        systemctl enable --now cron 2>/dev/null || systemctl enable --now crond 2>/dev/null
    elif command_exists service; then
        service cron restart 2>/dev/null || service crond restart 2>/dev/null
    else
        _warn "CRON NO WORKING "
        tput cuu1 && tput dl1
    fi
    _ok " CRON INIT "
    tput cuu1 && tput dl1
}

install_fim () {
    local fecha=`date +"%d-%m-%Y"`;
    unset name
    [[ -d /bin/ejecutar ]] && rm -rf /bin/ejecutar
    mkdir /bin/ejecutar
    [[ -e /bin/ejecutar/menu_credito ]] && echo "" || echo "LOCAL INSTALLER" > /bin/ejecutar/menu_credito && chmod +x /bin/ejecutar/menu_credito

    # Check for local toolmaster
    if [[ -f "/etc/adm-lite/toolmaster.py" ]]; then
        cp /etc/adm-lite/toolmaster.py /etc/ADMcgh/bin/SBdm
    else
         echo "Warning: toolmaster.py not found locally"
    fi

    chmod +x /etc/ADMcgh/bin/SBdm
    [[ -e /bin/toolmaster ]] && rm -f /bin/toolmaster
    ln -s /etc/ADMcgh/bin/SBdm /bin/toolmaster &>/dev/null

    cat <<EOF > /etc/ADMcgh/bin/upLIC
#!/bin/bash
# Autor: Henry Chumo
# Alias : ChumoGH
# Ejecutar en 2º plano para no colgar la terminal

{
    ## 1 - LIMPIEZA DE DNS
    ip -s -s neigh flush all &> /dev/null
    IFACE=$(ip route | grep default | awk '{print $5}' | head -1)
    ip neigh flush dev "$IFACE" &> /dev/null

    systemctl restart systemd-resolved.service &> /dev/null

    ## 2 - CACHE DEL SISTEMA
    echo 3 > /proc/sys/vm/drop_caches
    echo 3 > /proc/sys/vm/drop_caches 1>/dev/null 2>/dev/null
    swapoff -a && swapon -a 1>/dev/null 2>/dev/null

    ## Matar kswapd0 si está corriendo
    killall kswapd0 > /dev/null 2>&1

    ## 3 - REINICIO DE SERVICIO DE RED
    if systemctl list-unit-files | grep -q "NetworkManager"; then
        systemctl restart NetworkManager &>/dev/null
    elif systemctl list-unit-files | grep -q "systemd-networkd"; then
        systemctl restart systemd-networkd &>/dev/null
    elif systemctl list-unit-files | grep -q "network-online.target"; then
        systemctl restart network-online.target &>/dev/null
    elif systemctl list-unit-files | grep -q "networking.service"; then
        systemctl restart networking.service &>/dev/null		
    elif systemctl list-unit-files | grep -q "network.service"; then
        systemctl restart network &>/dev/null
    fi

} &

EOF
    chmod +x /etc/ADMcgh/bin/upLIC
    [[ -e /bin/upLIC ]] && rm -f /bin/upLIC
    ln -s /etc/ADMcgh/bin/upLIC /bin/upLIC &>/dev/null
    crontab -l > /root/cron &> /dev/null
    echo "@reboot /bin/autoboot" >> /root/cron.tmp
    awk '!a[$0]++' /root/cron.tmp > /root/cron
    crontab /root/cron &>/dev/null
    rm -f /root/cron
    echo "* * * * * root bash  /bin/autoboot" >> /etc/crontab
    awk '!a[$0]++' /etc/crontab > /etc/crontab.temp
    mv /etc/crontab.temp /etc/crontab
    setup_cron

    # BASHRC setup (simplified)
    sed -i "/ADMcgh/d" /etc/bash.bashrc
    echo 'if ! [ $(id -u) = 0 ]; then
  echo "Non-root user"
else
  export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/
  upLIC &>/dev/null
  killall menu &> /dev/null
  /bin/autoboot &> /dev/null
  echo -e " SERVIDOR INSTALADO EL : '${fecha}'"
  echo -e " Teclee menu para ver el MENU."
fi
' > /etc/ADMcgh/bashrc
    echo -e 'source /etc/ADMcgh/bashrc' >> /etc/bash.bashrc

    [[ -e $HOME/lista ]] && rm $HOME/lista
    echo -e "0" > /bin/ejecutar/uskill
    [[ -e /bin/ejecutar/menu_credito ]] && echo "" || echo "LOCAL USER" > /bin/ejecutar/menu_credito && chmod +x /bin/ejecutar/menu_credito
    echo "Verified LOCAL USER" > /bin/ejecutar/exito
    print_center -verd "NOMBRE AGREGADO EXITOSAMENTE"

    fun_add_name_dom
    msg -bar3
    print_center -verd " ADMcgh Configurado Exitosamente!"
    print_center -verd  " RECOMENDABLE ACCEDER COMO ROOT y/o ADMINISTRADOR"
    msg -bar3
    print_center -verd  " Para acceder al MENU, DISFRUTA LA ESTANCIA!"
    msg -bar3

    [[ -e /root/name ]] && figlet "$(less /root/name)" | lolcat || tittle
    return
}

spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

install_iniNEW () {
    local ED=`echo -e "\e[3;32mINSTALADO\e[0m"` &>/dev/null
    local EF=`echo -e "\033[91mFALLO DE INSTALACION"` &>/dev/null
    _error=0
    msg -bar3
    echo -e "\033[97m"
    print_center -azu  "     -- \033[41mINSTALAREMOS LO NECESARIO PARA EL ADM\033[0m --"
    print_center "\033[97m\n$(msg -bar3)\033[0m"

    locale-gen en_US.UTF-8 > /dev/null 2>&1
    update-locale LANG=en_US.UTF-8 > /dev/null 2>&1

    [[ $(dpkg --get-selections|grep -w "ufw"|head -1) ]] && apt-get purge ufw -y &>/dev/null
    paquetes=(bsdmainutils sudo cron userMOD screen nginx nload htop python python3 python3-pip nodejs npm lsof psmisc socat bc netcat net-tools cowsay nmap jq iptables)
    install_pack "${paquetes[@]}"

    iptables -F &>/dev/null
    iptables -t nat -F &>/dev/null
    iptables -t mangle -F &>/dev/null
    iptables -X &>/dev/null
    iptables -P INPUT ACCEPT &>/dev/null
    iptables -P FORWARD ACCEPT &>/dev/null
    iptables -P OUTPUT ACCEPT &>/dev/null

    [[ $(dpkg --get-selections|grep -w "nginx"|head -1) ]] && {
        echo '
server {
        listen 81 default_server;
        listen [::]:81 default_server;
        root /var/www/html;
        index index.html index.htm index.php;
        server_name _;
        location / {
                try_files $uri $uri/ =404;
        }
}
' > /etc/nginx/sites-available/default
        rm -rf /usr/share/nginx/html
        sudo ln -s /var/www/html /usr/share/nginx/html
        service nginx restart &>/dev/null
    }
    rm -rf $HOME/install
    msg -bar3
    echo -e " ${FlT} GRACIAS POR SU AMABLE ESPERA !! ${FlT}"
    msg -bar3
}

install_pack(){
    export DEBIAN_FRONTEND=noninteractive && export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/

    local i=0
    for pk in "$@"; do
        pk_mayus=$(echo "$pk" | tr '[:lower:]' '[:upper:]')
        if [[ ${pk} = "userMOD" ]]; then
            # Using local file if available, otherwise skip or warn
            if [[ -f "/etc/adm-lite/add_new_user.cpp" ]]; then
                 # Compilation or copy might be needed here, assuming binary exists or compiling source
                 # Original script downloaded a binary. We have 'add_new_user.cpp' in pack3.
                 # Let's try to compile it if g++ is present
                 if command -v g++ >/dev/null; then
                    g++ /etc/adm-lite/add_new_user.cpp -o /etc/ADMcgh/bin/useradd
                 else
                    echo "WARNING: g++ not found, cannot compile add_new_user.cpp"
                 fi
            fi

            if [[ -f "/etc/ADMcgh/bin/useradd" ]]; then
                 chmod +x /etc/ADMcgh/bin/useradd
                 [[ ! -e /bin/add_new_user ]] && ln -s /etc/ADMcgh/bin/useradd /bin/add_new_user
            fi
            pk='adduser'
        else
            apt-get install ${pk} -y &>/dev/null
        fi

        [[ $(dpkg --get-selections|grep -w "${pk}"|head -1) ]] && {
            echo -e "\r  - [ ${CHeko} ] \e[3;32mINSTALACION CORRECTA \e[0m${pk_mayus} "
        } || {
            echo -e "\r  - [${aLerT}] \033[91mERROR INSTALANDO ${pk_mayus} [${aLerT}]"
            let _error++
        }
    done
}

valid_fun () {
    [[ ! -d /etc/ADMcgh ]] && mkdir /etc/ADMcgh
    [[ ! -d /etc/ADMcgh/bin ]] && mkdir /etc/ADMcgh/bin

    msg -bar3
    echo -e "  ADMcgh Manager - LOCAL VERSION"
    msg -bar3

    [[ -e /etc/ADMcgh/bin/AutoRestart ]] && rm -f /etc/ADMcgh/bin/AutoRestart
    [[ ! -e /bin/autoboot ]] && {
    echo '#!/bin/bash
clear
#INICIO AUTOMATICO' >/bin/autoboot
    chmod +x /bin/autoboot
    ln -s /bin/autoboot /etc/ADMcgh/bin/AutoRestart &>/dev/null
    }

    crontab -r >/dev/null 2>&1
    (
        crontab -l 2>/dev/null
        echo "@reboot /bin/autoboot"
        echo "* * * * * /bin/autoboot"
    ) | crontab -
    echo ""
    #
    echo '#!/bin/bash
# Creado por @ChumoGH
SCPdir="/etc/adm-lite"
cd ${SCPdir} && ./menu' > /bin/menu && chmod +x /bin/menu
    #
    echo '#!/bin/bash
# Creado por @ChumoGH
SCPdir="/etc/adm-lite"
[[ $1 = "-fix" ]] && {
rm -f /etc/folteto
rm -f /var/log/auth.log*
echo '' > /var/log/auth.log
cp /bin/adm /bin/menu
}
cd ${SCPdir} && ./menu' > /bin/cgh && chmod +x /bin/cgh
    #
    echo '#!/bin/bash
# Creado por @ChumoGH
SCPdir="/etc/adm-lite"
cd ${SCPdir} && ./menu $1' > /bin/adm && chmod +x /bin/adm
    #
    echo -e " SECTORES DE INICIO AGREGADOS "
    sleep 2s
    tput cuu1 && tput dl1
    setup_cron
    service ssh restart >/dev/null 2>&1

    install_iniNEW

    [[ ! -d /var/www ]] && mkdir /var/www
    [[ ! -d /var/www/html ]] && mkdir /var/www/html
    install_fim

    if [[ -f "/etc/adm-lite/plugin.html" ]]; then
        cp /etc/adm-lite/plugin.html /var/www/html/index.html
    fi

    bash /etc/ADMcgh/bin/upLIC &>/dev/null
    rm -rf $HOME/lista*
    rm -rf $HOME/cron*
    return
}

valid_fun
