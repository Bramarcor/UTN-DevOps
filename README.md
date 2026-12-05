# UTN-DevOps

# Práctica 4 – Jenkins Pipelines

## Objetivo

El objetivo de esta práctica es configurar un **pipeline de Jenkins** definido mediante un archivo `Jenkinsfile` versionado en el repositorio de infraestructura, y hacer que Jenkins lo ejecute obteniendo el código desde un **repositorio de aplicación** y corriendo al menos una **prueba unitaria**.

La práctica es incremental: se apoya en la Unidad 3, donde Jenkins se instala y configura mediante **Puppet**. Sobre esa base se agrega el pipeline, el runtime de Go necesario para compilar y testear la aplicación, y la definición del job de Jenkins.

## Tecnologías utilizadas

- **Vagrant:** administración y ejecución del entorno virtual.
- **Ubuntu 22.04:** sistema operativo de la máquina virtual.
- **Puppet:** automatización del aprovisionamiento y gestión de configuración.
- **Jenkins:** servidor de integración continua y ejecución de pipelines.
- **Go:** lenguaje de la aplicación y de sus pruebas unitarias.
- **Git / GitHub:** versionado de la infraestructura y del código de la aplicación.

## Repositorios

| Repositorio | Rama | Contenido |
|---|---|---|
| [Bramarcor/UTN-DevOps](https://github.com/Bramarcor/UTN-DevOps) | `unidad-4-jenkins` | Infraestructura, manifiestos de Puppet y `Jenkinsfile` |
| [Bramarcor/utn-devops-app](https://github.com/Bramarcor/utn-devops-app) | `unidad-2` | Aplicación en Go y pruebas unitarias |

La rama `unidad-4-jenkins` se creó a partir de los últimos cambios de `unidad-3-puppet`.

## Actividades realizadas

- Reutilización del entorno virtual y del aprovisionamiento con Puppet de la Unidad 3.
- Automatización del firmado del certificado y de la aplicación del catálogo de Puppet durante `vagrant up`.
- Instalación de Go 1.27.4 mediante Puppet para compilar y testear la aplicación.
- Creación del archivo `Jenkinsfile` versionado en la rama `unidad-4-jenkins`.
- Configuración de un job de tipo Pipeline que toma la definición desde el repositorio.
- Integración del repositorio de aplicación dentro del pipeline.
- Ejecución de las pruebas unitarias de la aplicación desde Jenkins.
- Verificación del resultado del build y de la visualización del pipeline.

## Ejecución de la práctica

### 1. Preparación del entorno

Desde una terminal ubicada en el repositorio, ingresar al directorio de trabajo y cambiar a la rama correspondiente:

```bash
git clone https://github.com/Bramarcor/UTN-DevOps.git
cd utn-devops
git checkout unidad-4-jenkins
```

Iniciar y aprovisionar la máquina virtual:

```bash
vagrant up
```

`vagrant up` instala Puppet, firma el certificado del agente, aplica el catálogo y deja Jenkins y Go instalados. La primera ejecución tarda varios minutos porque descarga e instala Jenkins.

Conectar con la máquina virtual (opcional, para verificar):

```bash
vagrant ssh
```

### 2. Configuración inicial de Jenkins

Esta parte se realiza una sola vez desde la interfaz web.

> **Credenciales de Jenkins:** el usuario administrador que se debe crear es **`admin`** y la contraseña es **`utndevops`**.

Abrir en el navegador del equipo anfitrión:

[http://127.0.0.1:8082](http://127.0.0.1:8082)

#### 2.1. Obtener el código de desbloqueo

La primera vez, Jenkins muestra la pantalla **Unlock Jenkins** y pide un código inicial. Obtenerlo dentro de la máquina virtual:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Copiar el código que devuelve el comando y pegarlo en la pantalla de desbloqueo.

#### 2.2. Instalar los plugins sugeridos

Seleccionar **Install suggested plugins** y esperar a que termine la instalación.

> Es importante instalar los plugins sugeridos: el pipeline necesita los plugins de Pipeline, Git y Timestamper.

#### 2.3. Crear el usuario administrador

Completar el formulario con estas credenciales:

| Campo | Valor |
|---|---|
| Usuario | `admin` |
| Contraseña | `utndevops` |
| Nombre completo | `admin` |
| Correo electrónico | el correo que corresponda al equipo |

Finalizar la configuración y, cuando Jenkins vuelva al inicio de sesión, ingresar con:

| Campo | Valor |
|---|---|
| Usuario | `admin` |
| Contraseña | `utndevops` |

### 3. Creación del job de Pipeline

En Jenkins, crear un nuevo item con estas opciones:

- **Nombre:** `utn-devops-pipeline`
- **Tipo:** Pipeline
- **Definition:** Pipeline script from SCM
- **SCM:** Git
- **Repository URL:** `https://github.com/Bramarcor/UTN-DevOps.git`
- **Branch Specifier:** `*/unidad-4-jenkins`
- **Script Path:** `hostConfigs/jenkins/Jenkinsfile`

Guardar y ejecutar **Build Now**.

### 4. Pipeline

El archivo `hostConfigs/jenkins/Jenkinsfile` define un pipeline declarativo con los siguientes stages:

| Stage | Acción |
|---|---|
| `Checkout app` | Clona el repositorio `utn-devops-app` (rama `unidad-2`) en el directorio `app/`. |
| `Build` | Ejecuta `go build ./...` sobre la aplicación. |
| `Unit tests` | Ejecuta `go test ./... -v` y muestra el resultado de las pruebas. |

El pipeline incluye además un trigger `cron('H/5 * * * *')` para volver a ejecutarse cada pocos minutos y detectar los cambios mergeados en el repositorio de aplicación. Como la máquina virtual está en una red local (NAT), no se utiliza un webhook de GitHub.

El trigger por cron se registra después del primer build, por lo que la primera ejecución se lanza manualmente con **Build Now**.

### 5. Verificación de la configuración

Verificar que el servicio de Jenkins esté activo:

```bash
sudo systemctl status jenkins
```

Comprobar el puerto de escucha:

```bash
sudo ss -ltnp | grep ':8082'
```

Validar el manifiesto de Puppet:

```bash
sudo puppet parser validate /etc/puppet/code/environments/production/modules/jenkins/manifests/init.pp
```

Verificar que Go esté instalado:

```bash
go version
```

### 6. Finalización

Salir de la máquina virtual:

```bash
exit
```

Detener la máquina virtual desde la terminal del equipo anfitrión:

```bash
vagrant halt
```

## Repositorio de aplicación y pruebas unitarias

La aplicación se encuentra en [Bramarcor/utn-devops-app](https://github.com/Bramarcor/utn-devops-app), rama `unidad-2`. Es una aplicación web en Go que utiliza PostgreSQL.

Las pruebas unitarias están en `main_test.go` y cubren:

- Lectura de variables de entorno (`getenv`).
- Escapado de comodines de `LIKE` (`escaparLike`).
- Validaciones del handler de guardado: método incorrecto, dato vacío y dato demasiado largo.
- Respuesta `404` para rutas desconocidas.

Para ejecutarlas manualmente:

```bash
go test ./... -v
```

Las pruebas no requieren una base de datos: validan funciones puras y los caminos que responden antes de acceder a PostgreSQL.

## Estructura de archivos

```
hostConfigs/
├── puppet/
│   ├── puppet.conf        # configuración del master y del agente
│   ├── site.pp            # qué clases se aplican a cada nodo
│   └── init_jenkins.pp    # módulo que instala Jenkins y Go
└── jenkins/
    └── Jenkinsfile        # definición del pipeline (rama unidad-4-jenkins)
```

Los manifiestos de Puppet se almacenan en **`hostConfigs/puppet/`**.

Vagrant copia los archivos a la máquina virtual y `Vagrant.bootstrap.sh` los ubica en su lugar definitivo:

- `puppet.conf` → `/etc/puppet/puppet.conf`
- `site.pp` → `/etc/puppet/code/environments/production/manifests/site.pp`
- `init_jenkins.pp` → `/etc/puppet/code/environments/production/modules/jenkins/manifests/init.pp`

## Resultado esperado

Obtener un pipeline de Jenkins funcional que:

1. Obtenga el código del repositorio de aplicación.
2. Compile la aplicación.
3. Ejecute sus pruebas unitarias.
4. Muestre el resultado en la visualización del pipeline y en el historial de builds.

## Entregables

- Repositorio de infraestructura: [https://github.com/Bramarcor/UTN-DevOps](https://github.com/Bramarcor/UTN-DevOps) (rama `unidad-4-jenkins`).
- Repositorio de aplicación: [https://github.com/Bramarcor/utn-devops-app](https://github.com/Bramarcor/utn-devops-app) (rama `unidad-2`).
- Directorio de manifiestos de Puppet: `hostConfigs/puppet/`.
- Capturas de pantalla del pipeline y de la ejecución del build.

## Observaciones

- Puppet Master y Puppet Agent se ejecutan en la misma máquina virtual con fines didácticos.
- El puerto de acceso configurado para Jenkins es `8082`. Se define con un drop-in de systemd (`/etc/systemd/system/jenkins.service.d/override.conf`) para no modificar el archivo que instala el paquete.
- El aprovisionamiento es idempotente: si la máquina ya tiene Jenkins y Go instalados, `vagrant up` solo aplica las diferencias y no revoca el certificado.
- La configuración inicial de Jenkins (wizard, usuario administrador, plugins y creación del job) se realiza manualmente; el resto del entorno queda automatizado con Vagrant y Puppet.
- Si se utiliza Git Bash en Windows, no es necesario ejecutar el comando `set PATH` indicado para CMD en la guía original.
