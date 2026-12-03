# UTN-DevOps

# Práctica 1 – Aprovisionamiento de un servidor web con Vagrant

## Objetivo

El objetivo de esta práctica es dejar instaladas y configuradas las tres herramientas que serán la base del resto de los trabajos prácticos: **Git**, **VirtualBox** (o VMware) y **Vagrant**, y comprobar su funcionamiento aprovisionando una máquina virtual con un servidor web de ejemplo.

A través de un único flujo documentado y versionado, Vagrant crea una máquina virtual Ubuntu, instala y configura Apache y publica un sitio de ejemplo, de manera que el entorno se pueda crear y reproducir con un solo comando. VirtualBox o VMware actúan como proveedor de la máquina virtual, y Git permite versionar la configuración del entorno.

El sitio queda accesible desde el equipo anfitrión, lo que permite comprobar que la máquina virtual, la red y el servidor web quedaron correctamente configurados.

## Tecnologías utilizadas

- **Vagrant:** administración y ejecución del entorno virtual.
- **Ubuntu 22.04:** sistema operativo de la máquina virtual.
- **Apache:** servidor web que publica la aplicación.
- **HTML, CSS y JavaScript:** tecnologías de la aplicación de ejemplo.

## Actividades realizadas

- Instalación de las herramientas base: Git, VirtualBox (o VMware) y Vagrant.
- Preparación y puesta en marcha del entorno virtual con Vagrant.
- Creación de una partición de intercambio (swap) para evitar errores de memoria.
- Instalación y configuración del servidor web Apache.
- Configuración de un sitio virtual y desactivación del sitio por defecto.
- Descarga de la aplicación web desde su repositorio.
- Verificación del funcionamiento del sitio desde el navegador.

## Ejecución de la práctica

### 1. Preparación del entorno

Desde una terminal, clonar el repositorio, entrar al directorio de trabajo y cambiar a la rama correspondiente:

```bash
git clone https://github.com/Bramarcor/UTN-DevOps.git
cd utn-devops
git checkout unidad-1-vagrant
```

Iniciar y aprovisionar la máquina virtual:

```bash
vagrant up
```

La primera vez tarda unos minutos: descarga la imagen de Ubuntu, instala Apache, configura el sitio y clona la aplicación. Si algo falla a mitad de camino, se puede volver a ejecutar `vagrant up` o `vagrant provision`.

### 2. Acceso al sitio

Desde el navegador del equipo anfitrión, ingresar a:

[http://localhost:8081](http://localhost:8081)

Debería verse la página principal de la aplicación web.

### 3. Verificación de la configuración

Conectarse con la máquina virtual:

```bash
vagrant ssh
```

Verificar que Apache esté corriendo:

```bash
systemctl status apache2
```

Comprobar que el sitio responda dentro de la máquina virtual:

```bash
curl -I http://localhost
```

Revisar los archivos de la aplicación:

```bash
ls /var/www/utn-devops-app/public
```

### 4. Finalización

Salir de la máquina virtual:

```bash
exit
```

Detener la máquina virtual desde la terminal del equipo anfitrión:

```bash
vagrant halt
```

## Estructura de los archivos

```
Vagrantfile                       # definición de la máquina virtual
Vagrant.bootstrap.sh              # aprovisionamiento de la VM
Configs/devops.site.conf          # configuración del sitio de Apache
```

`Vagrantfile` copia la configuración de Apache a la máquina virtual y ejecuta `Vagrant.bootstrap.sh`, que hace esto:

- Actualiza los paquetes e instala Apache.
- Crea una partición swap de 2 GB y la agrega a `/etc/fstab`.
- Copia `devops.site.conf` a `/etc/apache2/sites-available`.
- Activa el sitio y desactiva el sitio por defecto.
- Clona la aplicación en `/var/www/utn-devops-app` (rama `unidad-1`).

## Resultado esperado

Obtener un sitio web funcional servido por Apache sobre una máquina virtual creada y aprovisionada automáticamente por Vagrant, comprendiendo cómo se define un entorno virtual, cómo se configura la red y cómo se automatiza la instalación del software.

## Observaciones

- El sitio se expone en el puerto `8081` del host, que se redirige al puerto `80` de la máquina virtual.
- Si el puerto `8081` está ocupado, Vagrant avisa. En el `Vagrantfile` se puede cambiar el número de la derecha por otro libre:

  ```ruby
  config.vm.network "forwarded_port", guest: 80, host: 8081
  ```

  Después hay que correr `vagrant reload` y usar el puerto nuevo en el navegador.
- Si se usa Windows con Hyper-V o WSL2 activo, VirtualBox puede dar problemas. En ese caso hay que desactivar Hyper-V o usar VMware.
- Si se usa una Mac con chip M1/M2/M3, VirtualBox no funciona; el `Vagrantfile` ya elige una imagen compatible para VMware.
- Si aparece un error de `vagrant-vbguest` al arrancar, es un plugin viejo. Se puede desinstalar con `vagrant plugin uninstall vagrant-vbguest` y volver a intentar.
- El clonado de la aplicación requiere que el repositorio `utn-devops-app` de la cátedra sea público.
- Si el sitio no abre, revisar el estado del servidor con `systemctl status apache2` y los logs en `/var/log/apache2/`.

## Repositorios

- Infraestructura (este repo): rama `unidad-1-vagrant`.
- Aplicación: https://github.com/Fichen/utn-devops-app, rama `unidad-1`.
