# Práctica 2 - Unidad 2 (Docker)

Este repositorio levanta una VM Ubuntu con Vagrant. Dentro de la VM se instala Docker y
quedan corriendo dos contenedores: uno con la aplicación web (Go) y otro con la base de
datos PostgreSQL. La aplicación guarda datos en la base y los muestra en el navegador.

La aplicación está en otro repositorio, en la rama `unidad-2`. El aprovisionamiento la
clona solo, no hace falta bajarla a mano.

## Antes de empezar

Instalá Git, Vagrant y VirtualBox. No necesitás Docker en tu máquina: se instala dentro
de la VM.

Si usás Windows y tenés Hyper-V o WSL2 activo, VirtualBox puede dar problemas. En ese
caso desactivá Hyper-V o usá VMware. Si tenés una Mac con chip M1/M2/M3, VirtualBox no
funciona; usá VMware (el Vagrantfile ya elige una imagen compatible).

## Paso a paso

1. Clonar el repositorio y entrar a la rama de la unidad 2:

   ```bash
   git clone https://github.com/Bramarcor/UTN-DevOps.git
   cd UTN-DevOps
   git checkout unidad-2-docker
   ```

2. Levantar la VM:

   ```bash
   vagrant up
   ```

   La primera vez tarda entre 10 y 15 minutos. Descarga la imagen de Ubuntu, instala
   Docker, clona la aplicación y arma los contenedores. Si algo falla a mitad de camino,
   volvé a ejecutar `vagrant up` o `vagrant provision`.

3. Cuando termina, abrí en el navegador:

   ```
   http://localhost:8085
   ```

4. Probala: escribí algo en el campo, tocá "Guardar" y fijate que aparezca como último
   dato guardado. También podés buscar lo que guardaste antes.

## Si el puerto 8085 está ocupado

Vagrant avisa que no puede usar el puerto. Abrí el `Vagrantfile`, buscá esta línea y
cambiá el número de la derecha por otro libre (por ejemplo 8086):

```ruby
config.vm.network "forwarded_port", guest: 8080, host: 8085
```

Después corré `vagrant reload` y usá el puerto nuevo en el navegador.

## Qué hace `vagrant up`

El script `provision/unidad-2-docker.sh` se ejecuta solo y hace esto:

- Desinstala Apache y borra la aplicación de la unidad 1.
- Instala Docker desde el repositorio oficial.
- Clona la app de la rama `unidad-2` en `/opt/appTp2`.
- Construye la imagen con el `Dockerfile` del repositorio.
- Crea la red `devops-net` y el volumen `pgdata`.
- Levanta PostgreSQL y después la aplicación.

Los datos de la base quedan en el volumen `pgdata`, así que no se pierden cuando se
reinicia el contenedor o se vuelve a aprovisionar.

## Comandos que vas a usar

```bash
vagrant up           # crear y levantar la VM
vagrant provision    # volver a ejecutar el aprovisionamiento
vagrant ssh          # entrar a la VM
vagrant halt         # apagar la VM
vagrant reload       # reiniciar (por ejemplo, después de tocar el Vagrantfile)
vagrant destroy -f   # borrar la VM y la base de datos
```

Para ver los contenedores y los datos guardados:

```bash
vagrant ssh
docker ps
docker exec devops-db psql -U devops -d devopsdb -c "SELECT * FROM data_devops;"
```

## Problemas comunes

- **"Vagrant cannot forward the specified ports"**: el puerto está ocupado, cambialo
  como se explica más arriba.
- **"VT-x is not available"**: la virtualización está desactivada en la BIOS o Hyper-V
  la está usando.
- **El clonado de la app falla**: el repositorio de la aplicación tiene que ser público.
- **La página no abre**: revisá que los contenedores estén arriba con `docker ps` y
  mirá los logs con `docker logs devops-app`.
- **Error de `vagrant-vbguest` al arrancar**: es un plugin viejo. Desinstalalo con
  `vagrant plugin uninstall vagrant-vbguest` y volvé a intentar.

## Repositorios

- Infraestructura (este repo): rama `unidad-2-docker`.
- Aplicación: https://github.com/Bramarcor/utn-devops-app, rama `unidad-2`.

Si el repositorio o la rama de la aplicación cambian, se editan las dos primeras
variables de `provision/unidad-2-docker.sh` y se corre `vagrant provision`.
