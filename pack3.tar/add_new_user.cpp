#include <iostream>
#include <string>
#include <vector>
#include <cstdlib>
#include <unistd.h>
#include <sstream>
#include <ctime>
#include <iomanip>
#include <fstream>

// Reconstructed C++ source code for add_new_user.bin
// Based on disassembly and analysis of the binary.

// Function to calculate expiration date string (YYYY-MM-DD) based on days from now
std::string get_expiry_date(int days) {
    std::time_t t = std::time(nullptr);
    std::tm* now = std::localtime(&t);
    
    // Add days
    now->tm_mday += days;
    std::mktime(now); // Normalize
    
    char buffer[20];
    std::strftime(buffer, sizeof(buffer), "%Y-%m-%d", now);
    return std::string(buffer);
}

void addNewUser(const std::string& nombre, const std::string& clave, int dias, 
                const std::string& limite, char newfile, char ovpnauth, 
                const std::string& identidad) {
    
    // Calculate expiration date
    std::string expiry_date = get_expiry_date(dias);

    // 1. Create system user
    // Command reconstruction:
    // useradd -M -s /bin/false -e [EXPIRY] -K PASS_MAX_DAYS=[LIMIT] -p $(openssl passwd -1 [CLAVE]) -c '[IDENTIDAD]' [NOMBRE]
    std::ostringstream cmd_useradd;
    cmd_useradd << "useradd -M -s /bin/false -e " << expiry_date 
                << " -K PASS_MAX_DAYS=" << limite 
                << " -p $(openssl passwd -1 " << clave << ") "
                << "-c '" << identidad << "' " << nombre;
    
    // Execute useradd
    int ret = std::system(cmd_useradd.str().c_str());
    if (ret != 0) {
        std::cerr << "ERROR AL AÑADIR USUARIO" << std::endl;
        return; 
    }

    // 2. OpenVPN Easy-RSA operations
    // Strings found: "cd /etc/openvpn/easy-rsa/", "./easyrsa build-client-full [NOMBRE] nopass"
    std::string easy_rsa_dir = "/etc/openvpn/easy-rsa/";
    std::ostringstream cmd_easyrsa;
    
    cmd_easyrsa << "cd " << easy_rsa_dir << " && "
                << "./easyrsa build-client-full " << nombre << " nopass > /dev/null 2>&1";
    
    std::system(cmd_easyrsa.str().c_str());

    // 3. Conditional Logic for 'newfile' (Embed Certs)
    // Based on disassembly, if newfile is 's' or 'S', it appends certs to the .ovpn file.
    // Note: The logic to read the cert contents is approximated here.
    if (newfile == 's' || newfile == 'S') {
        std::string filename = nombre + ".ovpn";
        std::ofstream ovpn_file(filename, std::ios::app);
        if (ovpn_file.is_open()) {
             // In the binary, it reads ca.crt, client.crt, client.key, ta.key 
             // and embeds them.
             // Placeholder logic:
             ovpn_file << "<ca>\n" << "[Content of ca.crt]" << "\n</ca>\n";
             ovpn_file << "<cert>\n" << "[Content of " << nombre << ".crt]" << "\n</cert>\n";
             ovpn_file << "<key>\n" << "[Content of " << nombre << ".key]" << "\n</key>\n";
             ovpn_file << "<tls-auth>\n" << "[Content of ta.key]" << "\n</tls-auth>\n";
             ovpn_file.close();
        }
    }

    // 4. Conditional Logic for 'ovpnauth' (Embed Credentials)
    // Based on disassembly, if ovpnauth is 's' or 'S', it appends user/pass.
    if (ovpnauth == 's' || ovpnauth == 'S') {
        std::string filename = nombre + ".ovpn";
        std::ofstream ovpn_file(filename, std::ios::app);
        if (ovpn_file.is_open()) {
             ovpn_file << "<auth-user-pass>\n";
             ovpn_file << nombre << "\n";
             ovpn_file << clave << "\n";
             ovpn_file << "</auth-user-pass>\n";
             ovpn_file.close();
        }
    }

    // 5. Packaging the config (zip)
    // Zip the .ovpn file
    std::ostringstream cmd_zip;
    cmd_zip << "zip ./" << nombre << ".zip ./" << nombre << ".ovpn > /dev/null 2>&1";
    std::system(cmd_zip.str().c_str());
    
    // Clean up .ovpn file
    std::ostringstream cmd_rm;
    cmd_rm << "rm ./" << nombre << ".ovpn"; 
    std::system(cmd_rm.str().c_str());

    // 6. Print success
    std::cout << " USUARIO " << nombre << " AÑADIDO EXITOSAMENTE" << std::endl;
}

int main(int argc, char* argv[]) {
    // Check root
    if (geteuid() != 0) {
        std::cerr << "Tienes que ser root para ejecutar este programa." << std::endl; 
        return 1;
    }

    // Check arguments
    if (argc != 8) {
        std::cout << "===============" << std::endl;
        std::cout << " ADMcgh V2.2.0 " << std::endl;
        std::cout << "===============" << std::endl;
        std::cout << "Uso: [NOMBRE] [CLAVE] [DIAS] [LIMITE] [newfile] [ovpnauth] [IDENTIDAD]" << std::endl;
        std::cout << "  [NOMBRE]       Nombre del usuario." << std::endl;
        std::cout << "  [CLAVE]        Clave del usuario." << std::endl;
        std::cout << "  [DIAS]         Días de validez." << std::endl;
        std::cout << "  [LIMITE]       Límite de conexiones (PASS_MAX_DAYS?)." << std::endl;
        std::cout << "  [newfile]      Nombre del nuevo archivo." << std::endl;
        std::cout << "  [ovpnauth]     Autenticación OVPN." << std::endl;
        std::cout << "  [IDENTIDAD]    Identidad del usuario (Nombre de Usuario en SSH)." << std::endl;
        return 1;
    }

    // Parse arguments
    std::string nombre = argv[1];
    std::string clave = argv[2];
    int dias = 0;
    try {
        dias = std::stoi(argv[3]);
    } catch (...) {
        std::cerr << "Error: DIAS debe ser un número entero." << std::endl;
        return 1;
    }
    std::string limite = argv[4];
    
    // Passed as single characters
    char newfile = argv[5][0];
    char ovpnauth = argv[6][0];
    
    std::string identidad = argv[7];

    addNewUser(nombre, clave, dias, limite, newfile, ovpnauth, identidad);

    return 0;
}
