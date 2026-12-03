# UTN-DevOps

# Práctica 2 – Aprovisionamiento de una aplicación con Docker

## Objetivo

El objetivo de esta práctica es introducir los conceptos básicos de **containerización y aprovisionamiento de infraestructura mediante Docker**, utilizando una aplicación web como ejemplo.

A través de la definición de una imagen (`Dockerfile`) y de contenedores, se busca automatizar la instalación y la puesta en marcha de una aplicación y de su base de datos, aislando cada componente en su propio contenedor y dejando que Vagrant realice el aprovisionamiento de la máquina virtual.

La aplicación utilizada es una aplicación web escrita en Go que guarda datos en una base PostgreSQL y los muestra en el navegador. El código vive en otro repositorio y el aprovisionamiento lo clona solo.

## Tecnologías utilizadas

- **Vagrant:** administración y ejecución del entorno virtual.
- **Ubuntu 22.04:** sistema operativo de la máquina virtual.
- **Docker:** construcción de la imagen y ejecución de los contenedores.
- **PostgreSQL:** base de datos de la aplicación, en un contenedor aparte.
- **Go:** lenguaje de la aplicación de ejemplo.

## Actividades realizadas

- Preparación y puesta en marcha del entorno virtual con Vagrant.
- Limpieza del software instalado en la práctica anterior (Apache de la unidad 1).
- Instalación de Docker desde su repositorio oficial.
- Construcción de la imagen de la aplicación a partir del `Dockerfile`.
- Creación de una red y un volumen para los contenedores.
- Puesta en marcha de PostgreSQL y de la aplicación.
- Verificación del funcionamiento desde el navegador y de la persistencia de los datos.

## Ejecución de la práctica

### 1. Preparación del entorno

Desde una terminal, clonar el repositorio, entrar al directorio de trabajo y cambiar a la rama correspondiente:

```bash
git clone https://github.com/Bramarcor/UTN-DevOps.git
cd utn-devops
git checkout unidad-2-docker
```

Iniciar y aprovisionar la máquina virtual:

```bash
vagrant up
```

La primera vez tarda entre 10 y 15 minutos: descarga la imagen de Ubuntu, instala Docker, clona la aplicación y arma los contenedores. Si algo falla a mitad de camino, se puede volver a ejecutar `vagrant up` o `vagrant provision`.

### 2. Acceso a la aplicación

Desde el navegador del equipo anfitrión, ingresar a:

[http://localhost:8085](http://localhost:8085)

En la página se puede escribir un dato, guardarlo y verificar que quede registrado como último dato guardado. También se pueden buscar los datos guardados antes.

### 3. Verificación de la configuración

Conectarse con la máquina virtual:

```bash
vagrant ssh
```

Comprobar que los contenedores estén corriendo:

```bash
docker ps
```

Consultar los datos guardados en PostgreSQL:

```bash
docker exec devops-db psql -U devops -d devopsdb -c "SELECT * FROM data_devops;"
```

Los datos quedan en el volumen `pgdata`, así que se mantienen aunque se reinicie el contenedor o se vuelva a aprovisionar.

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
Dockerfile                        # imagen de la aplicación
provision/unidad-2-docker.sh      # aprovisionamiento de la VM
Vagrantfile                       # definición de la máquina virtual
```

`Vagrantfile` copia el `Dockerfile` a la máquina virtual y ejecuta `provision/unidad-2-docker.sh`, que hace esto:

- Desinstala Apache y borra la aplicación de la unidad 1.
- Instala Docker desde el repositorio oficial.
- Clona la aplicación de la rama `unidad-2` en `/opt/appTp2`.
- Construye la imagen con el `Dockerfile`.
- Crea la red `devops-net` y el volumen `pgdata`.
- Levanta PostgreSQL y después la aplicación.

## Resultado esperado

Obtener una aplicación web funcional, con su base de datos, corriendo en contenedores Docker sobre una máquina virtual aprovisionada automáticamente por Vagrant, comprendiendo cómo se construye una imagen, cómo se comunican los contenedores y cómo se conservan los datos.

## Observaciones

- La aplicación se expone en el puerto `8085` del host, que se redirige al `8080` de la máquina virtual.
- Si el puerto `8085` está ocupado, Vagrant avisa. En el `Vagrantfile` se puede cambiar el número de la derecha por otro libre:

  ```ruby
  config.vm.network "forwarded_port", guest: 8080, host: 8085
  ```

  Después hay que correr `vagrant reload` y usar el puerto nuevo en el navegador.
- Si se usa Windows con Hyper-V o WSL2 activo, VirtualBox puede dar problemas. En ese caso hay que desactivar Hyper-V o usar VMware.
- Si se usa una Mac con chip M1/M2/M3, VirtualBox no funciona; el `Vagrantfile` ya elige una imagen compatible para VMware.
- Si aparece un error de `vagrant-vbguest` al arrancar, es un plugin viejo. Se puede desinstalar con `vagrant plugin uninstall vagrant-vbguest` y volver a intentar.
- El clonado de la aplicación requiere que el repositorio `utn-devops-app` sea público.
- Si la página no abre, revisar que los contenedores estén arriba con `docker ps` y mirar los logs con `docker logs devops-app`.

## Repositorios

- Infraestructura (este repo): rama `unidad-2-docker`.
- Aplicación: https://github.com/Bramarcor/utn-devops-app, rama `unidad-2`.
