# ADMcgh - Advanced VPS Management Script

## Overview
ADMcgh is a comprehensive management suite for Linux servers, designed to simplify the administration of VPS environments. It provides a robust set of tools for managing users, network protocols, and system optimizations, all from a user-friendly terminal-based menu.

## Key Features

### 🔐 User Management
*   **SSH & Dropbear**: Easily create, delete, and manage user accounts.
*   **Protocol Support**: Manage users for SSH, Dropbear, SSL/TLS, and OpenVPN.
*   **Monitoring**: View online users, connection limits, and expiration dates.
*   **Access Control**: Lock/Unlock users and set expiration limits.

### 🌐 Network Protocols & Tunneling
*   **V2Ray & XRay**: Install and manage V2Ray/XRay protocols with multi-user support.
*   **Shadowsocks**: Deploy Shadowsocks-Libev or Shadowsocks-R.
*   **VPN Services**: Automated installation and configuration for OpenVPN.
*   **Tunneling**: Configure Stunnel (SSL/TLS), BadVPN (UDP), and more.
*   **Websockets**: Support for Python-based proxies and Websocket over SSH.

### 🛠️ System Optimization & Tools
*   **System Cleanup**: Tools to free up RAM and cache.
*   **Security**: Fail2Ban integration and block torrent traffic.
*   **DNS**: Configure SlowDNS, TCP DNS, and custom DNS settings.
*   **Banners**: Customize SSH and Dropbear login banners.
*   **Diagnostic**: Speedtest and system resource monitoring.

## Installation
The project is designed to be self-contained. To install:

1.  Clone or download the repository.
2.  Run the setup script:
    ```bash
    apt update && apt upgrade && chmod +x setup.sh && ./setup.sh
    ```
3.  Access the menu by typing:
    ```bash
    menu
    ```

## Usage
Once installed, the `menu` command opens the interactive interface where you can navigate through numbered options to perform various administrative tasks.

---
*Note: This version has been optimized for offline stability and open access, removing external license dependencies.*
