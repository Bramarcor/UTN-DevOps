# Configuracion para los nodos por defecto. En este caso no se aplica nada.
node default { }

# Configuracion del nodo agente. El nombre tiene que coincidir con el hostname
# de la maquina virtual (Vagrantfile) y con el certname de puppet.conf.
node 'utn-devops.localhost' {

  # El modulo jenkins esta en
  # /etc/puppet/code/environments/production/modules/jenkins
  case $::operatingsystem {
    'Debian', 'Ubuntu': { include jenkins }
    default: { notify { "$::operatingsystem no esta soportado": } }
  }
}
