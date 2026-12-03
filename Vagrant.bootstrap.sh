#!/bin/bash
#
# Aprovisionamiento de la Practica 3 (Unidad 3 - Puppet).
# Instala Puppet Master y Puppet Agent en la misma maquina virtual, copia los
# manifiestos transferidos por Vagrant y deja el agente listo para conectarse.
#
# La instalacion de Jenkins no se hace aca: la aplica el agente de Puppet a
# partir del manifiesto hostConfigs/puppet/init_jenkins.pp.

PUPPET_DIR="/etc/puppet"
ENVIRONMENT_DIR="${PUPPET_DIR}/code/environments/production"
PUPPET_MODULES="${ENVIRONMENT_DIR}/modules"

### Paquetes base ###
sudo apt-get update
sudo apt-get install -y ca-certificates curl

### Instalacion de Puppet ###
if [ ! -x "$(command -v puppet)" ]; then
  # Habilito los repositorios donde estan los paquetes de Puppet
  sudo add-apt-repository universe -y
  sudo add-apt-repository multiverse -y
  sudo apt-get update

  # Puppet Master y Puppet Agent
  sudo apt-get install -y puppet-master
  sudo apt-get install -y puppet

  # Necesario para que el maestro y el agente tengan la misma hora
  sudo timedatectl set-timezone America/Argentina/Buenos_Aires

  # El certificado que se genera al instalar depende del nombre por defecto,
  # que no es el nuestro, asi que lo borro y dejo que se regenere
  sudo rm -rf /var/lib/puppet/ssl

  # El usuario puppet tiene que poder reiniciar los servicios sin password
  sudo usermod -a -G sudo,puppet puppet

  # Estructura de directorios del entorno de produccion
  sudo mkdir -p $ENVIRONMENT_DIR/{manifests,modules,hieradata}
  sudo mkdir -p $PUPPET_MODULES/jenkins/{manifests,files}
fi

### Configuracion de Puppet ###
# Archivo de configuracion del maestro y del agente
if [ -f "/tmp/puppet.conf" ]; then
  sudo mv -f /tmp/puppet.conf $PUPPET_DIR/puppet.conf
fi

# Manifiesto del nodo y modulo de Jenkins
if [ -f "/tmp/site.pp" ]; then
  sudo mv -f /tmp/site.pp $ENVIRONMENT_DIR/manifests/site.pp
fi
if [ -f "/tmp/init_jenkins.pp" ]; then
  sudo mv -f /tmp/init_jenkins.pp $PUPPET_MODULES/jenkins/manifests/init.pp
fi

# Al detener e iniciar los servicios se regeneran los certificados
echo "Reiniciando el servicio puppetmaster"
sudo systemctl stop puppet 2>/dev/null || true
sudo systemctl stop puppetmaster || true
sudo systemctl start puppetmaster

# Queda el agente habilitado; los manifiestos se aplican a mano con
# "sudo puppet agent -t" una vez firmado el certificado (ver README).
# Se limpian los certificados previos del nodo para que el agente tenga que
# pedir uno nuevo la primera vez.
sudo puppet node clean utn-devops.localhost || true
sudo puppet agent --enable
