#!/bin/bash
set -o pipefail

# Environment setup
killall apt apt-get &> /dev/null
export DEBIAN_FRONTEND=noninteractive
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/

# Directories
SCPdir="/etc/adm-lite"
SCPinstal="$HOME/install"
LOCAL_PACK3_DIR="./pack3.tar"
LOCAL_UTILS_DIR="./utils"
MSG_FILE="/bin/ejecutar/msg"

mkdir -p /bin/ejecutar
mkdir -p "$SCPdir"

# Load 'msg' function library
if [[ -f "$LOCAL_UTILS_DIR/msg" ]]; then
    echo "Loading local msg file..."
    cp "$LOCAL_UTILS_DIR/msg" "$MSG_FILE"
    chmod +x "$MSG_FILE"
    source "$MSG_FILE"
else
    echo "Warning: 'msg' file not found in $LOCAL_UTILS_DIR. Using fallback output."
    msg() { echo "---------------------------------------------------"; }
    print_center() { echo "$*"; }
    _sleepColor() { sleep 1; }
fi

# Basic System Config
msg -bar3
print_center " PREPARING SYSTEM "
msg -bar3

dpkg --configure -a &>/dev/null
apt --fix-broken install -y &>/dev/null

fun_ip(){
    MIP=$(ip addr | grep 'inet' | grep -v inet6 | grep -vE '127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | head -1)
    if [[ -z "$MIP" ]]; then
        MIP=$(wget -qO- ipv4.icanhazip.com)
    fi
    echo "$MIP" > /bin/ejecutar/IPcgh
}

install_local_files() {
    msg -bar3
    print_center " INSTALLING LOCAL FILES "
    msg -bar3

    echo "Copying files from $LOCAL_PACK3_DIR and $LOCAL_UTILS_DIR to $SCPdir..."

    if [[ -d "$LOCAL_PACK3_DIR" ]]; then
        cp -r "$LOCAL_PACK3_DIR"/* "$SCPdir/"
    else
        echo "Error: Directory $LOCAL_PACK3_DIR not found!"
    fi

    if [[ -d "$LOCAL_UTILS_DIR" ]]; then
        cp -r "$LOCAL_UTILS_DIR"/* "$SCPdir/"
        if [[ -f "$SCPdir/menu2_decoded.sh" ]]; then
            mv "$SCPdir/menu2_decoded.sh" "$SCPdir/menu"
            echo "Renamed menu2_decoded.sh to menu."
        fi
    else
        echo "Error: Directory $LOCAL_UTILS_DIR not found!"
    fi

    chmod +x "$SCPdir"/*
    echo "Files installed."
}

function_verify () {
    # Setting up some verification files/configs expected by the script
    echo "verify" > /bin/verifysys
    echo 'MOD @ChumoGH ChumoGHADM' > /usr/lib/licence

    # PAM config (kept from original)
    if ! dpkg --get-selections | grep -q "libpam-cracklib"; then
        apt-get install libpam-cracklib -y &> /dev/null
    fi

    echo '# Modulo @ChumoGH
password [success=1 default=ignore] pam_unix.so obscure sha512
password requisite pam_deny.so
password required pam_permit.so' > /etc/pam.d/common-password && chmod +x /etc/pam.d/common-password

    systemctl enable cron &>/dev/null

    # Disable IPv6
    sysctl -w net.ipv6.conf.all.disable_ipv6=1 &> /dev/null
    echo 'net.ipv6.conf.all.disable_ipv6 = 1' > /etc/sysctl.d/70-disable-ipv6.conf
    sysctl -p -f /etc/sysctl.d/70-disable-ipv6.conf &> /dev/null
}

main_install() {
    fun_ip
    function_verify
    install_local_files

    # Run the main pack script
    if [[ -f "$SCPdir/pack3.sh" ]]; then
        print_center " EXECUTING MAIN SCRIPT (pack3.sh) "
        bash "$SCPdir/pack3.sh"
    else
        echo "Error: $SCPdir/pack3.sh not found."
    fi
}

main_install

# Cleanup
rm -f setup.sh
