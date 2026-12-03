# UTN DevOps — Práctica 2 (Unidad 2: Docker)

Proyecto de infraestructura para la Práctica 2: una VM Ubuntu administrada con Vagrant
que instala Docker y levanta **dos contenedores**:

- **`devops-app`**: aplicación web en Go (imagen propia, puerto 8080).
- **`devops-db`**: PostgreSQL 16 con los datos guardados en el volumen `pgdata`.

La aplicación permite guardar un dato de texto, ver el último dato guardado y buscar
coincidencias; todo se persiste en la base de datos.

---

## Repositorios

| Repositorio | Rama | Contenido |
|---|---|---|
| `https://github.com/Bramarcor/UTN-DevOps` | `unidad-2-docker` | Infraestructura (Vagrant + Docker) |
| `https://github.com/Bramarcor/utn-devops-app` | `unidad-2` | Código de la aplicación (Go) |

> El repositorio de la aplicación debe ser **público**, porque el aprovisionamiento lo
> clona desde dentro de la VM sin credenciales.

---

## Requisitos

En la máquina donde se va a levantar el proyecto:

- **Git**
- **Vagrant** 2.3 o superior
- **VirtualBox** 7.x (Windows/Linux/Intel) o **VMware Desktop** (macOS con Apple Silicon)
- Virtualización habilitada en BIOS/UEFI (VT-x / AMD-V)
- ~4 GB de RAM libres y ~10 GB de disco
- Conexión a internet (descarga la imagen de Ubuntu y las imágenes de Docker)

No hace falta tener Docker instalado en la máquina host: Docker se instala dentro de la VM.

### Notas por sistema operativo

- **Windows:** si usás Hyper-V o WSL2, VirtualBox puede fallar. Desactivá Hyper-V o usá
  VMware Desktop como proveedor.
- **macOS Apple Silicon (M1/M2/M3):** VirtualBox no es compatible; usá VMware Desktop.
  El `Vagrantfile` ya elige una imagen compatible (`bento/ubuntu-22.04`) en `arm64`.
- **Linux:** VirtualBox requiere los módulos del kernel (`linux-headers`).

---

## Cómo levantar el proyecto

```bash
git clone https://github.com/Bramarcor/UTN-DevOps.git
cd UTN-DevOps
git checkout unidad-2-docker
vagrant up
```

La primera ejecución tarda entre **10 y 15 minutos** (descarga de la box de Ubuntu,
actualización de paquetes, instalación de Docker y build de la imagen Go).

Cuando termina, abrir en el navegador:

**http://localhost:8085**

> El puerto 8080 de la VM se publica en el **8085** del host para no chocar con otros
> servicios. Si el 8085 también está ocupado, cambiá en el `Vagrantfile`:
> ```ruby
> config.vm.network "forwarded_port", guest: 8080, host: 8085
> ```
> por otro puerto libre y ejecutá `vagrant reload`.

---

## Qué hace el aprovisionamiento

El script `provision/unidad-2-docker.sh` se ejecuta automáticamente con `vagrant up` y:

1. **Desinstala la práctica anterior:** apaga y purga Apache, y borra el sitio y la
   aplicación de la Unidad 1.
2. **Instala Docker** desde el repositorio oficial (solo si no está instalado).
3. **Descarga la aplicación** desde el repositorio y la rama configurados en
   `/opt/appTp2`.
4. **Construye la imagen** con el `Dockerfile` del proyecto.
5. **Crea la red `devops-net` y el volumen `pgdata`** (el volumen no se borra al
   reprovisionar).
6. **Levanta PostgreSQL**, espera a que acepte conexiones y **levanta la aplicación**.

Para volver a ejecutarlo sin recrear la VM:

```bash
vagrant provision
```

---

## Verificar que funciona

1. Abrir `http://localhost:8085`.
2. Escribir un dato (por ejemplo `Hola UTN DevOps`) y presionar **Guardar**.
3. El dato aparece como *"Último dato guardado"*.
4. Usar el buscador para encontrar datos anteriores.
5. Endpoints JSON disponibles:
   - `http://localhost:8085/api/dato`
   - `http://localhost:8085/api/buscar?q=UTN`

### Ver los contenedores

```bash
vagrant ssh
docker ps
```

Deberían aparecer `devops-app` y `devops-db`.

### Ver los datos en PostgreSQL

```bash
vagrant ssh
docker exec devops-db psql -U devops -d devopsdb -c "SELECT * FROM data_devops;"
```

### Probar la persistencia

```bash
vagrant ssh
docker restart devops-db
```

Esperar unos segundos, recargar la página: los datos siguen ahí, porque viven en el
volumen `pgdata` y no dentro del contenedor.

---

## Comandos útiles

| Comando | Qué hace |
|---|---|
| `vagrant up` | Crea y aprovisiona la VM |
| `vagrant provision` | Vuelve a ejecutar el aprovisionamiento |
| `vagrant ssh` | Entra a la VM por SSH |
| `vagrant halt` | Apaga la VM (conserva los datos) |
| `vagrant reload` | Reinicia la VM (aplica cambios del Vagrantfile) |
| `vagrant status` | Muestra el estado de la VM |
| `vagrant destroy -f` | Elimina la VM y **borra la base de datos** |

---

## Estructura del proyecto

```
Vagrantfile                     # definición de la VM y el provisioner
Dockerfile                      # imagen de la aplicación Go (multi-stage)
provision/unidad-2-docker.sh    # limpieza + Docker + deploy de los contenedores
```

Los archivos de la Unidad 1 (`Vagrant.bootstrap.sh`, `Configs/`) quedan en el
repositorio como historial, pero **no se usan** en esta práctica.

---

## Cambiar el repositorio o la rama de la aplicación

Al inicio de `provision/unidad-2-docker.sh`:

```bash
APP_REPO="${APP_REPO:-https://github.com/Bramarcor/utn-devops-app.git}"
APP_BRANCH="${APP_BRANCH:-unidad-2}"
```

Si el código de la app se mueve a otro repositorio o rama, cambiá esas dos variables y
ejecutá `vagrant provision`.

---

## Solución de problemas

**"Vagrant cannot forward the specified ports... already in use"**
Otro programa está usando el puerto del host. Cambiar el `host:` en el `Vagrantfile`
y ejecutar `vagrant reload`.

**"VT-x is not available" / error de virtualización en VirtualBox**
Habilitar VT-x/AMD-V en BIOS/UEFI o desactivar Hyper-V en Windows.

**`git clone` falla dentro de la VM**
El repositorio de la aplicación no existe o es privado. Tiene que ser público.

**El build de la imagen falla**
Revisar la conexión a internet de la VM y que la rama de la app exista.

**La página no carga en `localhost:8085`**
Verificar que los contenedores estén arriba:
```bash
vagrant ssh
docker ps
docker logs devops-app
```

**Quiero empezar de cero**
```bash
vagrant destroy -f
vagrant up
```
Esto borra también la base de datos.

**Error de `vagrant-vbguest` (`undefined method 'exists?' for class File`)**
Es un plugin viejo incompatible con Vagrant 2.4. El `Vagrantfile` ya lo desactiva,
pero si el error persiste, desinstalarlo:
```bash
vagrant plugin uninstall vagrant-vbguest
```
