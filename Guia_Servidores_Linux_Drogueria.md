# GUÍA COMPLETA: CONFIGURACIÓN DE SERVIDORES LINUX
## Droguería "VAS A ESTAR MEJORCITO"

---

## 📋 INFORMACIÓN DEL PROYECTO

**Dominio:** TIC.local  
**IP Servidor:** 192.168.10.5  
**Rango DHCP:** 192.168.10.10 - 192.168.10.14 (5 hosts)  
**Máscara de red:** 255.255.255.0  
**Gateway:** 192.168.10.1

---

## 1. CONFIGURACIÓN INICIAL DE MÁQUINAS VIRTUALES

### 1.1 Configuración de Ubuntu Server en VirtualBox

#### Recursos recomendados:
- **RAM:** 2048 MB (2 GB) mínimo, 4096 MB (4 GB) recomendado
- **Procesadores:** 2 CPUs
- **Disco duro:** 25 GB (dinámico)
- **Red:** Adaptador puente (Bridged Adapter) o Red NAT con reenvío de puertos

#### Pasos en VirtualBox:

1. Crear nueva máquina virtual:
   - Nombre: Ubuntu-Server-Drogueria
   - Tipo: Linux
   - Versión: Ubuntu (64-bit)

2. Configurar recursos:
   ```
   Sistema → Memoria: 2048 MB
   Sistema → Procesador: 2 CPUs
   Almacenamiento → Disco: 25 GB
   ```

3. Configurar red:
   ```
   Red → Adaptador 1: Activar
   Conectado a: Adaptador puente
   ```

4. Insertar ISO de Ubuntu Server y arrancar

5. Instalar Ubuntu Server (proceso estándar)

### 1.2 Configuración de Ubuntu Desktop

#### Recursos recomendados:
- **RAM:** 4096 MB (4 GB)
- **Procesadores:** 2 CPUs
- **Disco duro:** 25 GB
- **Red:** Adaptador puente (misma red que el servidor)

### 1.3 Configuración de Windows Client

#### Recursos recomendados:
- **RAM:** 4096 MB (4 GB)
- **Procesadores:** 2 CPUs
- **Disco duro:** 40 GB
- **Red:** Adaptador puente (misma red que el servidor)

---

## 2. CONFIGURACIÓN DE RED EN UBUNTU SERVER

### 2.1 Configurar interfaces de red en VirtualBox

**Configuración de adaptadores de red:**

**Adaptador 1 - WAN (Acceso a Internet):**
- Conectado a: Adaptador puente (toma red del anfitrión)
- Interfaz: enp0s3

**Adaptador 2 - LAN (Red Interna):**
- Conectado a: Red interna
- Nombre: intnet
- Interfaz: enp0s8

### 2.2 Configurar IP estática en el servidor

**Editar Netplan:**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

**Configuración completa:**

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: yes
    enp0s8:
      dhcp4: no
      addresses:
        - 192.168.10.5/24
```

**Ajustar permisos si hay warnings:**

```bash
sudo chmod 600 /etc/netplan/00-installer-config.yaml
```

**Aplicar cambios:**

```bash
sudo netplan apply
```

**Verificar configuración:**

```bash
ip a
```

Deberías ver:
- **enp0s3**: Con IP de tu red local (acceso a Internet)
- **enp0s8**: Con IP 192.168.10.5 (red LAN interna)

**Validar conexión a Internet:**

```bash
ping -c 4 8.8.8.8
ping -c 4 google.com
```

**Levantar la interfaz si es necesario:**

```bash
sudo ip link set enp0s8 up
```

---

## 3. SERVICIO SSH (OpenSSH Server)

### 3.1 Actualizar repositorios

```bash
sudo apt update
sudo apt upgrade -y
```

### 3.2 Instalación

```bash
sudo apt install openssh-server -y
```

### 3.3 Editar archivo de configuración SSH

```bash
sudo nano /etc/ssh/sshd_config
```

**Validar y ajustar las siguientes líneas:**

```
Port 22
#AddressFamily any
#ListenAddress 0.0.0.0
PermitRootLogin no
#StrictModes yes
#MaxAuthTries 6
#MaxSessions 10

PubkeyAuthentication yes

# To disable tunneled clear text passwords, change to no here!
PasswordAuthentication yes
#PermitEmptyPasswords no

# Change to yes to enable challenge-response passwords (beware issues with
# some PAM modules and threads)
KbdInteractiveAuthentication no

UsePAM yes

X11Forwarding yes
PrintMotd no

# Allow client to pass locale environment variables
AcceptEnv LANG LC_*

# override default of no subsystems
Subsystem       sftp    /usr/lib/openssh/sftp-server
```

### 3.4 Habilitar y arrancar el servicio SSH

```bash
sudo systemctl enable ssh
sudo systemctl start ssh
```

### 3.5 Verificar estado del servicio

```bash
sudo systemctl status ssh
```

Debe aparecer: **active (running)**

### 3.6 Verificar puerto 22

```bash
sudo ss -tulpn | grep :22
sudo netstat -tuln | grep :22
```

### 3.7 Conectar SSH desde cliente Ubuntu Desktop

**En el cliente Ubuntu Desktop:**

**Configurar tarjeta de red en VirtualBox:**
- Red interna
- Nombre: intnet

**Configurar IP manual (mismo rango del servidor):**

```bash
sudo nano /etc/netplan/01-network-manager-all.yaml
```

Contenido:

```yaml
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 192.168.10.10/24
      routes:
        - to: default
          via: 192.168.10.5
      nameservers:
        addresses:
          - 192.168.10.5
          - 8.8.8.8
```

Aplicar:

```bash
sudo netplan apply
```

**Probar conectividad hacia el servidor:**

```bash
ping -c 4 192.168.10.5
```

**Conectar por SSH al servidor:**

```bash
ssh usuario@192.168.10.5
```

### 3.8 Conectar SSH desde cliente Windows

**Validar IP (debe estar en mismo rango del servidor):**

```cmd
ipconfig
```

Si no está en el rango correcto, configurar IP estática:
- IP: 192.168.10.11
- Máscara: 255.255.255.0
- Gateway: 192.168.10.5
- DNS: 192.168.10.5

**Conectar por SSH desde PowerShell:**

```powershell
ssh usuario@192.168.10.5
```

**O usar PuTTY:**
1. Host Name: 192.168.10.5
2. Port: 22
3. Connection Type: SSH
4. Click "Open"

### 3.9 Validar quién está conectado por SSH en el servidor

```bash
who
w
last
```

### 3.10 Cerrar conexión SSH desde cliente

```bash
exit
```

o presionar `Ctrl + D`

---

## 4. SERVICIO DHCP (isc-dhcp-server)

### 4.1 Validar si el servicio DHCP está instalado

```bash
dpkg -l | grep isc-dhcp-server
```

### 4.2 Instalación

```bash
sudo apt update
sudo apt install isc-dhcp-server -y
```

### 4.3 Asignar la interfaz de red

**Editar archivo de configuración de interfaces:**

```bash
sudo nano /etc/default/isc-dhcp-server
```

**Modificar la línea INTERFACESv4:**

```
INTERFACESv4="enp0s8"
INTERFACESv6=""
```

**Nota:** Guarda con `Ctrl+O` y cierra con `Ctrl+X`.

### 4.4 Configurar el servidor DHCP

**Editar archivo de configuración principal:**

```bash
sudo nano /etc/dhcp/dhcpd.conf
```

**Comentar o eliminar las líneas de ejemplo y agregar al final:**

```
# Configuración global
default-lease-time 600;
max-lease-time 7200;
authoritative;

# Subred de la droguería TIC.local
subnet 192.168.10.0 netmask 255.255.255.0 {
    range 192.168.10.10 192.168.10.14;
    option routers 192.168.10.5;
    option subnet-mask 255.255.255.0;
    option domain-name-servers 192.168.10.5;
    option domain-name "TIC.local";
}
```

**Nota:** El servidor (192.168.10.5) está fuera del rango dinámico (10-14).

### 4.5 Probar la sintaxis de configuración

```bash
sudo dhcpd -t
```

Si hay errores, revisarlos antes de continuar.

### 4.6 Reiniciar y habilitar el servicio

```bash
sudo systemctl restart isc-dhcp-server
sudo systemctl enable isc-dhcp-server
```

### 4.7 Verificar estado del servicio

```bash
sudo systemctl status isc-dhcp-server
```

Debe mostrar: **active (running)**

### 4.8 Probar desde el cliente Ubuntu Desktop

**En el cliente Ubuntu Desktop:**

**Modificar configuración de Netplan para usar DHCP:**

```bash
sudo nano /etc/netplan/01-network-manager-all.yaml
```

Cambiar a:

```yaml
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    enp0s3:
      dhcp4: yes
```

Aplicar:

```bash
sudo netplan apply
```

**O solicitar IP manualmente:**

```bash
sudo dhclient -v enp0s3
```

**Verificar IP asignada:**

```bash
ip a
```

Debe mostrar una IP en el rango 192.168.10.10 - 192.168.10.14

**Verificar información DHCP:**

```bash
cat /var/lib/dhcp/dhclient.leases
```

**Probar conectividad:**

```bash
ping -c 4 192.168.10.5
```

### 4.9 Ver asignaciones DHCP en el servidor

```bash
sudo cat /var/lib/dhcp/dhcpd.leases
```

### 4.10 Comandos útiles para DHCP

```bash
# Subir interfaz de red
sudo ip link set enp0s8 up

# Probar sintaxis de configuración
sudo dhcpd -t

# Asignar IP temporal para pruebas
sudo ip addr add 192.168.10.1/24 dev enp0s8

# Editar configuración de red
sudo nano /etc/netplan/00-installer-config.yaml

# Solicitar IP desde cliente
sudo dhclient -v enp0s8

# Liberar IP actual
sudo dhclient -r enp0s8

# Apagar servidor
sudo shutdown -h now
```

---

## 5. SERVICIO DNS (Bind9)

### 5.1 Instalación de paquetes necesarios

```bash
sudo apt update
sudo apt install bind9 bind9utils bind9-doc -y
```

### 5.2 Configurar permisos de red y reenviadores

**Editar archivo de opciones:**

```bash
sudo nano /etc/bind/named.conf.options
```

**Configuración:**

```
options {
    directory "/var/cache/bind";
    
    forwarders {
        8.8.8.8;
        8.8.4.4;
    };
    
    dnssec-validation auto;
    listen-on-v6 { any; };
    allow-query { any; };
    recursion yes;
};
```

### 5.3 Validar sintaxis

```bash
sudo named-checkconf
```

Si no hay errores, no mostrará nada.

### 5.4 Crear directorio para zonas DNS

```bash
sudo mkdir -p /etc/bind/zonas
sudo chown bind:bind /etc/bind/zonas
sudo chmod 755 /etc/bind/zonas
```

### 5.5 Declarar las zonas DNS

**Editar archivo de zonas locales:**

```bash
sudo nano /etc/bind/named.conf.local
```

**Agregar:**

```
// Zona directa para TIC.local
zone "TIC.local" {
    type master;
    file "/etc/bind/zonas/db.TIC.local";
};

// Zona inversa para 192.168.10
zone "10.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/zonas/db.10.168.192";
};
```

### 5.6 Validar sintaxis

```bash
sudo named-checkconf /etc/bind/named.conf.local
```

### 5.7 Crear archivo de zona directa

**Copiar plantilla base:**

```bash
sudo cp /etc/bind/db.empty /etc/bind/zonas/db.TIC.local
```

**Editar zona directa:**

```bash
sudo nano /etc/bind/zonas/db.TIC.local
```

**Contenido:**

```
;
; BIND data file for TIC.local
;
$TTL    604800
@       IN      SOA     TIC.local. root.TIC.local. (
                              2         ; Serial
                         604800         ; Refresh
                          86400         ; Retry
                        2419200         ; Expire
                         604800 )       ; Negative Cache TTL
;
; Servidor de nombres
@       IN      NS      ns.TIC.local.

; Registros A (direcciones IP)
@       IN      A       192.168.10.5
ns      IN      A       192.168.10.5
www     IN      A       192.168.10.5
servidor IN     A       192.168.10.5
ftp     IN      A       192.168.10.5
```

### 5.8 Validar sintaxis de zona directa

```bash
sudo named-checkzone TIC.local /etc/bind/zonas/db.TIC.local
```

Debe mostrar: **OK**

### 5.9 Crear archivo de zona inversa

**Copiar plantilla base:**

```bash
sudo cp /etc/bind/db.127 /etc/bind/zonas/db.10.168.192
```

**Editar zona inversa:**

```bash
sudo nano /etc/bind/zonas/db.10.168.192
```

**Contenido:**

```
;
; BIND reverse data file for 192.168.10
;
$TTL    604800
@       IN      SOA     TIC.local. root.TIC.local. (
                              1         ; Serial
                         604800         ; Refresh
                          86400         ; Retry
                        2419200         ; Expire
                         604800 )       ; Negative Cache TTL
;
; Servidor de nombres
@       IN      NS      ns.TIC.local.

; Registros PTR (resolución inversa)
5       IN      PTR     ns.TIC.local.
5       IN      PTR     www.TIC.local.
5       IN      PTR     servidor.TIC.local.
5       IN      PTR     ftp.TIC.local.
```

### 5.10 Validar sintaxis de zona inversa

```bash
sudo named-checkzone 10.168.192.in-addr.arpa /etc/bind/zonas/db.10.168.192
```

Debe mostrar: **OK**

### 5.11 Reiniciar el servicio Bind9

```bash
sudo systemctl restart bind9
sudo systemctl enable bind9
```

### 5.12 Validar estado del servicio

```bash
sudo systemctl status bind9
```

Debe mostrar: **active (running)**

### 5.13 Configurar el servidor para usar su propio DNS

**Editar Netplan:**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

**Actualizar nameservers:**

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: yes
    enp0s8:
      dhcp4: no
      addresses:
        - 192.168.10.5/24
      nameservers:
        addresses:
          - 192.168.10.5
          - 8.8.8.8
```

**Aplicar cambios:**

```bash
sudo netplan apply
```

### 5.14 Pruebas de DNS desde el servidor

**Prueba de zona directa:**

```bash
dig TIC.local
dig www.TIC.local
dig @192.168.10.5 www.TIC.local
nslookup www.TIC.local
```

**Prueba de zona inversa:**

```bash
dig -x 192.168.10.5
dig @192.168.10.5 -x 192.168.10.5
nslookup 192.168.10.5
```

**Ping por nombre:**

```bash
ping -c 4 www.TIC.local
ping -c 4 TIC.local
```

### 5.15 Pruebas desde el cliente Ubuntu

**Verificar DNS configurado:**

```bash
cat /etc/resolv.conf
```

Debe mostrar:

```
nameserver 192.168.10.5
```

**Si no aparece, configurar temporalmente:**

```bash
sudo nano /etc/resolv.conf
```

Agregar:

```
nameserver 192.168.10.5
nameserver 8.8.8.8
```

**Pruebas desde cliente:**

```bash
# Zona directa
dig @192.168.10.5 www.TIC.local
nslookup www.TIC.local 192.168.10.5

# Zona inversa
dig @192.168.10.5 -x 192.168.10.5

# Ping
ping -c 4 www.TIC.local
ping -c 4 192.168.10.5
```

### 5.16 Integración con DHCP

El DHCP ya está configurado para proporcionar el DNS (192.168.10.5) a los clientes automáticamente.

---

## 6. SERVIDOR WEB (Apache2)

### 6.1 Instalación

```bash
sudo apt update
sudo apt install apache2 -y
```

### 6.2 Habilitar y verificar servicio

```bash
sudo systemctl start apache2
sudo systemctl enable apache2
sudo systemctl status apache2
```

Debe mostrar: **active (running)**

### 6.3 Configurar firewall (si está activo)

```bash
sudo ufw status
sudo ufw allow 'Apache'
sudo ufw allow 80/tcp
```

### 6.4 Crear directorio para el sitio web

```bash
sudo mkdir -p /var/www/TIC.local
```

### 6.5 Crear la página web de la droguería

**Crear index.html:**

```bash
sudo nano /var/www/TIC.local/index.html
```

**Copiar y pegar el siguiente contenido:**

```html
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Tienda Simple</title>
<style>
body {font-family: Arial, sans-serif; margin: 0; padding: 0; background: #f5f5f5; color: #333;}
header {background: #2e7d32; color: #fff; padding: 1em; text-align: center;}
.productos {display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1em; padding: 1em;}
.producto {background: #fff; padding: 1em; border-radius: 8px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); text-align: center;}
.producto img {width: 100%; height: 150px; object-fit: cover; border-radius: 6px;}
.precio {color: #2e7d32; font-weight: bold; margin: .5em 0;}
button {background: #2e7d32; color: white; border: none; padding: .5em 1em; border-radius: 4px; cursor: pointer;}
footer {text-align: center; background: #222; color: #ccc; padding: 1em; margin-top: 2em;}
</style>
</head>
<body>
<header>
<h1>DROGUERIA VAS A ESTAR MEJORCITO</h1>
</header>
<section class="productos">
<div class="producto">
<img src="https://via.placeholder.com/200" alt="Producto 1">
<h3>Producto 1</h3>
<p class="precio">$50.000</p>
<button>Agregar al carrito</button>
</div>
<div class="producto">
<img src="https://via.placeholder.com/200" alt="Producto 2">
<h3>Producto 2</h3>
<p class="precio">$75.000</p>
<button>Agregar al carrito</button>
</div>
<div class="producto">
<img src="https://via.placeholder.com/200" alt="Producto 3">
<h3>Producto 3</h3>
<p class="precio">$95.000</p>
<button>Agregar al carrito</button>
</div>
</section>
<footer>
<p>© 2025 Tienda Verde - Todos los derechos reservados</p>
</footer>
</body>
</html>
```

### 6.6 Crear archivo de configuración del VirtualHost

```bash
sudo nano /etc/apache2/sites-available/TIC.local.conf
```

**Contenido:**

```apache
<VirtualHost *:80>
    ServerName TIC.local
    ServerAlias www.TIC.local
    ServerAdmin webmaster@TIC.local
    
    DocumentRoot /var/www/TIC.local
    
    <Directory /var/www/TIC.local>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/TIC.local-error.log
    CustomLog ${APACHE_LOG_DIR}/TIC.local-access.log combined
</VirtualHost>
```

### 6.7 Validar sintaxis del archivo de configuración

```bash
sudo apache2ctl configtest
```

Debe mostrar: **Syntax OK**

### 6.8 Establecer permisos correctos

```bash
sudo chown -R www-data:www-data /var/www/TIC.local
sudo chmod -R 755 /var/www/TIC.local
```

### 6.9 Habilitar el sitio y deshabilitar el sitio por defecto

```bash
sudo a2ensite TIC.local.conf
sudo a2dissite 000-default.conf
```

### 6.10 Reiniciar Apache

```bash
sudo systemctl reload apache2
sudo systemctl restart apache2
```

### 6.11 Verificar estado de servicios

```bash
sudo systemctl status apache2
sudo systemctl status bind9
```

### 6.12 Pruebas desde el servidor

```bash
curl localhost
curl http://TIC.local
curl http://www.TIC.local
```

### 6.13 Pruebas desde el cliente

**Verificar DNS del cliente:**

```bash
cat /etc/resolv.conf
```

Debe tener:

```
nameserver 192.168.10.5
```

**Probar resolución DNS:**

```bash
ping -c 4 www.TIC.local
nslookup www.TIC.local
```

**Abrir navegador y acceder:**

- `http://192.168.10.5`
- `http://www.TIC.local`
- `http://TIC.local`

### 6.14 Solución de problema "Forbidden"

**Si aparece el error: "Forbidden – You don't have permission to access this resource"**

**Solución 1: Verificar permisos del directorio**

```bash
ls -la /var/www/TIC.local/
```

**Solución 2: Ajustar permisos**

```bash
sudo chmod -R 755 /var/www/TIC.local
sudo chown -R www-data:www-data /var/www/TIC.local
```

**Solución 3: Verificar configuración de Apache**

```bash
sudo nano /etc/apache2/sites-available/TIC.local.conf
```

Asegurar que tenga:

```apache
<Directory /var/www/TIC.local>
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
```

**Solución 4: Verificar usuario de Apache**

```bash
ps aux | grep apache2
```

El resultado debe mostrar **www-data**

**Cambiar grupo del archivo si es necesario:**

```bash
sudo chgrp www-data /var/www/TIC.local/index.html
```

**Reiniciar Apache:**

```bash
sudo systemctl restart apache2
```

### 6.15 Validar acceso correcto

```bash
curl -I http://www.TIC.local
```

Debe mostrar: **HTTP/1.1 200 OK**

---

## 7. SERVIDOR FTP (vsftpd)

### 7.1 Instalación

```bash
sudo apt update
sudo apt install vsftpd -y
```

### 7.2 Hacer respaldo de configuración

```bash
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.backup
```

### 7.3 Configurar vsftpd

**Editar archivo principal:**

```bash
sudo nano /etc/vsftpd.conf
```

**Buscar y modificar/descomentar estas líneas:**

```
# Escuchar en modo standalone
listen=YES
listen_ipv6=NO

# Deshabilitar acceso anónimo
anonymous_enable=NO

# Habilitar usuarios locales
local_enable=YES

# Permitir escritura
write_enable=YES

# Máscara para archivos creados
local_umask=022

# Habilitar mensajes de directorio
dirmessage_enable=YES

# Usar hora local
use_localtime=YES

# Habilitar logging de transferencias
xferlog_enable=YES

# Conectar desde puerto 20
connect_from_port_20=YES

# Enjaular usuarios en su directorio home
chroot_local_user=YES

# Directorio seguro para chroot
secure_chroot_dir=/var/run/vsftpd/empty

# Servicio PAM
pam_service_name=vsftpd

# Habilitar modo pasivo
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100

# Lista de usuarios permitidos
userlist_enable=YES
userlist_file=/etc/vsftpd.userlist
userlist_deny=NO

# Permitir escritura en chroot
allow_writeable_chroot=YES
```

### 7.4 Crear usuario para FTP

```bash
sudo adduser ftpuser
```

Establecer contraseña segura cuando lo solicite.

### 7.5 Agregar usuario a la lista permitida

```bash
echo "ftpuser" | sudo tee -a /etc/vsftpd.userlist
```

**Verificar:**

```bash
cat /etc/vsftpd.userlist
```

### 7.6 Crear carpeta VENTAS y archivo INVENTARIOS

```bash
# Crear carpeta VENTAS
sudo mkdir -p /home/ftpuser/VENTAS

# Crear archivo INVENTARIOS
sudo nano /home/ftpuser/VENTAS/INVENTARIOS.txt
```

**Contenido del archivo INVENTARIOS.txt:**

```
================================================================================
INVENTARIO - DROGUERIA VAS A ESTAR MEJORCITO
================================================================================
Fecha: Diciembre 2025
Responsable: Sistema FTP

PRODUCTOS EN STOCK:
-------------------
1. Acetaminofén 500mg - 1500 unidades
2. Ibuprofeno 400mg - 1200 unidades
3. Amoxicilina 500mg - 800 unidades
4. Loratadina 10mg - 950 unidades
5. Omeprazol 20mg - 600 unidades

PRODUCTOS PRÓXIMOS A VENCER:
-----------------------------
- Jarabe para la tos: 30 días
- Vitamina C: 45 días

PRODUCTOS EN PEDIDO:
--------------------
- Alcohol antiséptico: 500 unidades
- Mascarillas: 1000 unidades

================================================================================
```

**Establecer permisos:**

```bash
sudo chown -R ftpuser:ftpuser /home/ftpuser/VENTAS
sudo chmod -R 755 /home/ftpuser/VENTAS
```

### 7.7 Habilitar en el arranque

```bash
sudo systemctl enable vsftpd
```

### 7.8 Reiniciar servicio

```bash
sudo systemctl restart vsftpd
```

### 7.9 Verificar estado

```bash
sudo systemctl status vsftpd
```

Debe mostrar: **active (running)**

### 7.10 Configurar firewall (si está activo)

```bash
sudo ufw allow 20/tcp
sudo ufw allow 21/tcp
sudo ufw allow 40000:40100/tcp
sudo ufw status
```

### 7.11 Pruebas desde cliente con línea de comandos

**Desde Ubuntu Desktop:**

```bash
ftp 192.168.10.5
```

**Ingresar credenciales:**
- Usuario: ftpuser
- Contraseña: [la que creaste]

**Comandos útiles en FTP:**

```
ls                      # Listar archivos
pwd                     # Ver directorio actual
cd VENTAS              # Entrar a carpeta VENTAS
get INVENTARIOS.txt    # Descargar archivo
put archivo.txt        # Subir archivo
mkdir nueva_carpeta    # Crear directorio
delete archivo.txt     # Eliminar archivo
bye                    # Salir
```

### 7.12 Instalar FileZilla en el cliente

**Ubuntu Desktop:**

```bash
sudo apt update
sudo apt install filezilla -y
```

**Windows:**

Descargar desde: https://filezilla-project.org/

### 7.13 Comprobar instalación de FileZilla

```bash
filezilla --version
```

**O abrirlo desde el menú de aplicaciones.**

### 7.14 Conectar con FileZilla

**Abrir FileZilla:**

```bash
filezilla &
```

**Configurar conexión:**

1. **Host:** 192.168.10.5 (o ftp.TIC.local si DNS está configurado)
2. **Usuario:** ftpuser
3. **Contraseña:** [la que creaste]
4. **Puerto:** 21

**Click en "Conexión rápida"**

### 7.15 Transferir archivos con FileZilla

**Panel izquierdo:** Archivos locales del cliente  
**Panel derecho:** Archivos remotos del servidor

**Para descargar INVENTARIOS.txt:**
1. Navegar a `/VENTAS` en el panel derecho
2. Arrastrar `INVENTARIOS.txt` al panel izquierdo

**Para subir un archivo:**
1. Seleccionar archivo en panel izquierdo
2. Arrastrarlo a `/VENTAS` en panel derecho

### 7.16 Crear carpeta y archivos de prueba

**Desde FileZilla:**
1. Click derecho en panel derecho → "Crear directorio"
2. Nombre: "REPORTES"
3. Click derecho → "Crear archivo" → "reporte_mensual.txt"

**Desde línea de comandos:**

```bash
ftp 192.168.10.5
# Ingresar credenciales
cd VENTAS
mkdir REPORTES
bye
```

### 7.17 Probar si se crearon carpeta y archivo

**Desde el servidor:**

```bash
ls -la /home/ftpuser/VENTAS/
```

**Desde FileZilla:**

Actualizar vista (F5) y verificar en `/VENTAS/`

### 7.18 Verificar logs de FTP

```bash
sudo tail -f /var/log/vsftpd.log
```

O si no existe ese archivo:

```bash
sudo journalctl -u vsftpd -f
```

---

## 8. VERIFICACIÓN INTEGRAL DEL SISTEMA

### 8.1 Checklist de servicios

Verificar que todos los servicios estén activos:

```bash
sudo systemctl status ssh
sudo systemctl status isc-dhcp-server
sudo systemctl status bind9
sudo systemctl status apache2
sudo systemctl status vsftpd
```

### 8.2 Verificar puertos abiertos

```bash
sudo ss -tulpn | grep -E '(:22|:53|:80|:21)'
```

### 8.3 Prueba integral desde cliente

**1. SSH:**
```bash
ssh usuario@192.168.10.5
```

**2. DNS:**
```bash
nslookup www.TIC.local 192.168.10.5
```

**3. Web:**
- Abrir navegador: `http://www.TIC.local`

**4. FTP:**
- Conectar con FileZilla a 192.168.10.5

### 8.4 Verificar DHCP en cliente

```bash
# Ver configuración IP
ip a

# Ver información DHCP
sudo cat /var/lib/dhcp/dhclient.leases
```

---

## 9. COMANDOS ÚTILES DE ADMINISTRACIÓN

### 9.1 Gestión de servicios

```bash
# Ver estado
sudo systemctl status [servicio]

# Iniciar servicio
sudo systemctl start [servicio]

# Detener servicio
sudo systemctl stop [servicio]

# Reiniciar servicio
sudo systemctl restart [servicio]

# Habilitar al inicio
sudo systemctl enable [servicio]

# Ver logs
sudo journalctl -u [servicio] -f
```

### 9.2 Monitoreo del sistema

```bash
# Ver procesos
top
htop

# Ver uso de disco
df -h

# Ver memoria
free -h

# Ver conexiones de red
sudo netstat -tuln
```

### 9.3 Logs importantes

```bash
# Log general del sistema
sudo tail -f /var/log/syslog

# Log de Apache
sudo tail -f /var/log/apache2/access.log
sudo tail -f /var/log/apache2/error.log

# Log de vsftpd
sudo tail -f /var/log/vsftpd.log

# Log de DHCP
sudo tail -f /var/log/syslog | grep dhcp
```

---

## 10. SOLUCIÓN DE PROBLEMAS COMUNES

### 10.1 SSH no conecta

```bash
# Verificar estado
sudo systemctl status ssh

# Verificar firewall
sudo ufw status

# Reinstalar si es necesario
sudo apt install --reinstall openssh-server
```

### 10.2 DHCP no asigna IPs

```bash
# Revisar configuración
sudo named-checkconf /etc/dhcp/dhcpd.conf

# Ver logs
sudo journalctl -u isc-dhcp-server -n 50

# Verificar interfaz configurada
cat /etc/default/isc-dhcp-server
```

### 10.3 DNS no resuelve

```bash
# Verificar sintaxis
sudo named-checkconf
sudo named-checkzone TIC.local /etc/bind/db.TIC.local

# Ver logs
sudo journalctl -u bind9 -n 50

# Probar resolución local
dig @localhost www.TIC.local
```

### 10.4 Apache no muestra la página

```bash
# Verificar permisos
ls -la /var/www/html/

# Probar desde el servidor
curl localhost

# Ver logs de error
sudo tail -f /var/log/apache2/error.log
```

### 10.5 FTP rechaza conexión

```bash
# Verificar usuario en lista
cat /etc/vsftpd.userlist

# Ver logs
sudo journalctl -u vsftpd -n 50

# Probar conexión local
ftp localhost
```

---

## 11. CAPTURAS RECOMENDADAS PARA EVIDENCIAS

### Para cada servicio, tomar capturas de:

**SSH:**
- Conexión exitosa desde Ubuntu Desktop
- Conexión exitosa desde Windows
- Conexión exitosa desde PuTTY
- Comando `systemctl status ssh`

**DHCP:**
- Archivo de configuración `/etc/dhcp/dhcpd.conf`
- Comando `systemctl status isc-dhcp-server`
- Cliente obteniendo IP con `ip a`
- Archivo de leases `/var/lib/dhcp/dhcpd.leases`

**DNS:**
- Archivos de zona directa e inversa
- Resultado de `dig www.TIC.local`
- Resultado de `dig -x 192.168.10.5`
- Comando `systemctl status bind9`

**Apache:**
- Página web en navegador accediendo por IP
- Página web en navegador accediendo por nombre (www.TIC.local)
- Comando `systemctl status apache2`
- Contenido de `/var/www/html/index.html`

**FTP:**
- Conexión con FileZilla
- Listado de carpeta VENTAS
- Transferencia del archivo INVENTARIOS
- Comando `systemctl status vsftpd`

**Configuración de red:**
- Resultado de `ip a` en el servidor
- Archivo `/etc/netplan/00-installer-config.yaml`
- Prueba de `ping` a gateway e internet

---

## 12. CHECKLIST FINAL DE VERIFICACIÓN

### ✅ Configuración de MV
- [ ] MV Ubuntu Server instalada correctamente
- [ ] Recursos asignados (RAM, CPU, Disco)
- [ ] Red configurada en modo puente
- [ ] Ubuntu Desktop instalado
- [ ] Windows Client instalado

### ✅ Configuración de Red
- [ ] IP estática 192.168.10.5 configurada
- [ ] Gateway configurado (192.168.10.1)
- [ ] Conectividad a Internet verificada
- [ ] Ping entre máquinas funciona

### ✅ Servicio SSH
- [ ] OpenSSH instalado
- [ ] Servicio activo y habilitado
- [ ] Puerto 22 verific