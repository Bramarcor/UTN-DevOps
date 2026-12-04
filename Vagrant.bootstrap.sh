#!/bin/bash
#
# Aprovisionamiento de las Practicas 3 y 4 (Puppet + Jenkins).
# Instala Puppet Master y Puppet Agent en la misma maquina virtual, copia los
# manifiestos transferidos por Vagrant y los aplica para dejar Jenkins
# instalado y configurado sin pasos manuales.
#
# La instalacion de Jenkins no se hace con apt aca: la aplica el agente de
# Puppet a partir del manifiesto hostConfigs/puppet/init_jenkins.pp.

PUPPET_DIR="/etc/puppet"
ENVIRONMENT_DIR="${PUPPET_DIR}/code/environments/production"
PUPPET_MODULES="${ENVIRONMENT_DIR}/modules"
CERTNAME="utn-devops.localhost"

### Instalacion de Puppet (solo la primera vez) ###
if [ ! -x "$(command -v puppet)" ]; then
  echo "Instalando Puppet..."
  sudo apt-get update
  sudo apt-get install -y ca-certificates curl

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
  sudo mkdir -p "$ENVIRONMENT_DIR"/{manifests,modules,hieradata}
  sudo mkdir -p "$PUPPET_MODULES"/jenkins/{manifests,files}
fi

### Configuracion de Puppet ###
# Archivo de configuracion del maestro y del agente
if [ -f "/tmp/puppet.conf" ]; then
  sudo mv -f /tmp/puppet.conf "$PUPPET_DIR/puppet.conf"
fi

# Manifiesto del nodo y modulo de Jenkins
if [ -f "/tmp/site.pp" ]; then
  sudo mv -f /tmp/site.pp "$ENVIRONMENT_DIR/manifests/site.pp"
fi
if [ -f "/tmp/init_jenkins.pp" ]; then
  sudo mv -f /tmp/init_jenkins.pp "$PUPPET_MODULES/jenkins/manifests/init.pp"
fi

# Asegurar que el maestro este corriendo (no se reinicia para no interrumpir
# una VM que ya tiene Jenkins funcionando).
sudo systemctl enable puppetmaster >/dev/null 2>&1 || true
sudo systemctl start puppetmaster

# Esperar a que el maestro escuche en 8140 antes de usar el agente
for _ in $(seq 1 60); do
  if sudo ss -ltn 2>/dev/null | grep -q ':8140'; then
    break
  fi
  sleep 1
done

sudo puppet agent --enable

# En esta practica el maestro y el agente corren en la misma VM y comparten el
# certificado, por lo que normalmente el agente ya esta autenticado. La corrida
# en modo noop solo comprueba la autenticacion, sin aplicar cambios.
echo "Comprobando la autenticacion del agente"
sudo timeout 120 puppet agent -t --noop
rc=$?

if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
  echo "El agente no esta autenticado; se genera y firma un certificado nuevo"
  sudo puppet node clean "$CERTNAME" || true
  # Puppet 5 con Ruby 3 puede devolver 500 al pedir el certificado, pero igual
  # deja registrado el pedido; por eso este intento no corta el script.
  sudo timeout 120 puppet agent -t || true
  sudo puppet cert sign "$CERTNAME" || sudo puppet cert sign --all || true
fi

# Aplicar el catalogo. La primera vez instala Jenkins y puede tardar varios
# minutos; en las siguientes corridas solo corrige diferencias.
echo "Aplicando el catalogo de Puppet"
sudo timeout 1800 puppet agent -t
rc=$?

# Puppet devuelve 2 cuando aplico cambios: para Vagrant eso es exito.
if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
  echo "ERROR: puppet agent termino con codigo $rc"
  exit "$rc"
fi

echo "Aprovisionamiento completo"
