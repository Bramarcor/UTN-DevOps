# Modulo de Puppet que instala Jenkins desde el repositorio oficial.
class jenkins {

  # Directorio donde se guardan las claves de los repositorios
  file { '/etc/apt/keyrings':
    ensure => directory,
  }

  # Clave publica del repositorio de Jenkins
  exec { 'install_jenkins_key':
    command => '/usr/bin/curl -fsSL -o /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key',
    creates => '/etc/apt/keyrings/jenkins-keyring.asc',
    require => File['/etc/apt/keyrings'],
  }

  # Repositorio oficial de Jenkins (version LTS)
  file { '/etc/apt/sources.list.d/jenkins.list':
    ensure  => file,
    content => "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/\n",
    require => Exec['install_jenkins_key'],
  }

  # Actualiza el indice de paquetes cuando cambia el repositorio
  exec { 'apt-get update':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
    subscribe   => File['/etc/apt/sources.list.d/jenkins.list'],
  }

  # Java es un requisito de Jenkins
  $enhancers = ['fontconfig', 'openjdk-21-jre', 'jenkins']

  package { $enhancers:
    ensure  => installed,
    require => Exec['apt-get update'],
  }

  # Jenkins escucha en el puerto 8082 de la maquina virtual. Se configura con
  # un drop-in de systemd para no editar el archivo que instala el paquete
  # (una actualizacion de Jenkins lo pisaria).
  file { '/etc/systemd/system/jenkins.service.d':
    ensure => directory,
  }

  file { '/etc/systemd/system/jenkins.service.d/override.conf':
    ensure  => file,
    content => "[Service]\nEnvironment=\"JENKINS_PORT=8082\"\nTimeoutStartSec=300\n",
    require => File['/etc/systemd/system/jenkins.service.d'],
    before  => Package['jenkins'],
  }

  # Recarga systemd cuando cambia la configuracion del servicio
  exec { 'reload-systemctl':
    command     => '/bin/systemctl daemon-reload',
    refreshonly => true,
    subscribe   => File['/etc/systemd/system/jenkins.service.d/override.conf'],
  }

  # El servicio queda habilitado y corriendo. El paquete arranca Jenkins al
  # instalarse; si ya estaba corriendo con otra configuracion, el subscribe lo
  # reinicia para que tome el puerto nuevo.
  service { 'jenkins':
    ensure    => running,
    enable    => true,
    require   => [Package['jenkins'], Exec['reload-systemctl']],
    subscribe => File['/etc/systemd/system/jenkins.service.d/override.conf'],
  }
}
