# UTN-DevOps

# Práctica 3 – Instalación de Jenkins mediante Puppet

## Objetivo

El objetivo de esta práctica es instalar **Jenkins**, la herramienta de automatización de integración continua y despliegue (CI/CD), mediante **Puppet**, la herramienta de gestión de configuración de ambientes.

A través de la definición de manifiestos (`.pp`) se declara el estado deseado del entorno —repositorio, dependencias, paquete y servicio— y Puppet se encarga de aplicar los cambios necesarios para alcanzarlo. La comunicación entre el nodo maestro y el agente se realiza mediante certificados SSL emitidos por el propio maestro, y el agente envía periódicamente sus datos (facts) para que se verifique el estado declarado.

La práctica utiliza una máquina virtual Ubuntu administrada mediante Vagrant, donde Puppet Master y Puppet Agent se ejecutan en el mismo entorno con fines didácticos. El aprovisionamiento de Jenkins se realiza con Puppet directamente, sin usar el provisioner de Puppet que ofrece Vagrant.

## Tecnologías utilizadas

- **Vagrant:** administración y ejecución del entorno virtual.
- **Ubuntu 22.04:** sistema operativo de la máquina virtual.
- **Puppet:** automatización del aprovisionamiento y gestión de configuración.
- **Jenkins:** herramienta de automatización de integración continua y despliegue (CI/CD).

## Actividades realizadas

- Preparación y puesta en marcha del entorno virtual con Vagrant.
- Instalación y configuración de Puppet Master y Puppet Agent.
- Configuración del huso horario del nodo maestro para evitar errores en las sincronizaciones.
- Establecimiento de la comunicación y validación de certificados entre Master y Agent.
- Análisis de la estructura de módulos y manifiestos de Puppet.
- Creación y ejecución de directivas para instalar y configurar Jenkins.
- Configuración del servicio Jenkins para utilizar el puerto `8082`.
- Verificación del funcionamiento de Jenkins desde su interfaz web.

## Ejecución de la práctica

### 1. Preparación del entorno

Desde una terminal ubicada en el repositorio, ingresar al directorio de trabajo y cambiar a la rama correspondiente:

```bash
git clone https://github.com/Bramarcor/UTN-DevOps.git
cd utn-devops
git checkout unidad-3-puppet
```

Iniciar y aprovisionar la máquina virtual:

```bash
vagrant up --provision
```

Conectar con la máquina virtual:

```bash
vagrant ssh
```

### 2. Configuración de Puppet

Dentro de Ubuntu, ejecutar el agente para iniciar la comunicación con Puppet Master:

```bash
sudo puppet agent -t --debug
```

La primera ejecución no aplica nada todavía: crea el pedido de certificado y queda esperando que el maestro lo firme. Si el proceso se queda esperando (`waiting for certificate`), presionar `Ctrl + C`. Si aparece un error `500` al pedir el certificado, es un comportamiento conocido de Puppet 5 con Ruby 3; el pedido igual queda registrado. En ambos casos se puede comprobar con:

```bash
sudo puppet cert list
```

Firmar el certificado del agente desde el entorno que contiene Puppet Master:

```bash
sudo puppet cert sign utn-devops.localhost
```

Volver a ejecutar el agente para aplicar las configuraciones:

```bash
sudo puppet agent -t --debug
```

Este proceso instala y configura Jenkins mediante las directivas declaradas en los manifiestos de Puppet.

### 3. Verificación de la configuración

Consultar la estructura del módulo Jenkins:

```bash
ls -l /etc/puppet/code/environments/production/modules/jenkins/
```

Validar el manifiesto:

```bash
sudo puppet parser validate /etc/puppet/code/environments/production/modules/jenkins/manifests/init.pp
```

Verificar el estado del servicio Jenkins:

```bash
sudo systemctl status jenkins
```

Comprobar el puerto de escucha:

```bash
sudo ss -ltnp | grep ':8082'
```

### 4. Acceso a Jenkins

Desde el navegador del equipo anfitrión, ingresar a:

[http://127.0.0.1:8082](http://127.0.0.1:8082)

Para obtener la contraseña inicial de administrador, ejecutar dentro de Ubuntu:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Copiar la contraseña en la interfaz web y seleccionar **Install suggested plugins**.

Finalmente, crear el usuario administrador y completar la configuración inicial.

### 5. Finalización

Salir de la máquina virtual:

```bash
exit
```

Detener la máquina virtual desde la terminal del equipo anfitrión:

```bash
vagrant halt
```

## Estructura de los archivos de Puppet

```
hostConfigs/puppet/
├── puppet.conf        # configuración del master y del agente
├── site.pp            # qué clases se aplican a cada nodo
└── init_jenkins.pp    # módulo que instala y configura Jenkins
```

Vagrant copia estos archivos a la máquina virtual y `Vagrant.bootstrap.sh` los ubica en su lugar definitivo:

- `puppet.conf` → `/etc/puppet/puppet.conf`
- `site.pp` → `/etc/puppet/code/environments/production/manifests/site.pp`
- `init_jenkins.pp` → `/etc/puppet/code/environments/production/modules/jenkins/manifests/init.pp`

## Resultado esperado

Obtener una instancia funcional de Jenkins instalada y configurada automáticamente mediante Puppet, comprendiendo cómo utilizar manifiestos para declarar el estado deseado de un entorno y automatizar la administración de sus componentes.

**Alcance:** esta práctica contempla la instalación inicial de Jenkins y sus complementos sugeridos. No incluye la configuración de pipelines ni la ejecución de Jobs, ya que esos contenidos corresponden a etapas posteriores del curso.

## Observaciones

- Puppet Master y Puppet Agent se ejecutan en la misma máquina virtual con fines didácticos.
- La instalación y configuración de Jenkins se realiza mediante manifiestos de Puppet.
- El puerto de acceso configurado para Jenkins es `8082`. Se define con un drop-in de systemd (`/etc/systemd/system/jenkins.service.d/override.conf`) para no modificar el archivo que instala el paquete.
- Si se utiliza Git Bash en Windows, no es necesario ejecutar el comando `set PATH` indicado para CMD en la guía original.
