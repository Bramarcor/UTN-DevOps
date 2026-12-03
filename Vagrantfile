# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|

  # Compatibilidad con el plugin vagrant-vbguest instalado en otras unidades.
  if Vagrant.has_plugin?("vagrant-vbguest")
    config.vbguest.auto_update = false
  end

  # Imagen por defecto
  box = "ubuntu/jammy64"

  # En macOS con chip ARM se usa otra imagen
  if Vagrant::Util::Platform::architecture == "arm64"
    box = "bento/ubuntu-22.04"
  end

  config.vm.box = box
  config.vm.box_download_insecure = true

  # Nombre del nodo. Tiene que coincidir con el certname de puppet.conf
  # y con el nodo declarado en hostConfigs/puppet/site.pp.
  config.vm.hostname = "utn-devops.localhost"
  config.vm.boot_timeout = 1800

  # Jenkins escucha en el puerto 8082 dentro de la VM -> 8082 del host
  config.vm.network "forwarded_port", guest: 8082, host: 8082, auto_correct: true

  # Puppet Master
  config.vm.network "forwarded_port", guest: 8140, host: 8140, auto_correct: true

  # Directorio del proyecto -> /vagrant dentro de la VM
  config.vm.synced_folder ".", "/vagrant"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "utn-devops-unidad-3"
    vb.memory = "2048"
    vb.cpus = 2
  end

  config.vm.provider "vmware_desktop" do |vm|
    vm.memory = "2048"
    vm.cpus = 2
  end

  # Archivos de configuracion y manifiestos de Puppet
  config.vm.provision "file", source: "hostConfigs/puppet/puppet.conf", destination: "/tmp/puppet.conf"
  config.vm.provision "file", source: "hostConfigs/puppet/site.pp", destination: "/tmp/site.pp"
  config.vm.provision "file", source: "hostConfigs/puppet/init_jenkins.pp", destination: "/tmp/init_jenkins.pp"

  # Instalacion de Puppet y copia de los manifiestos a su ubicacion definitiva
  config.vm.provision "shell", path: "Vagrant.bootstrap.sh", run: "always"
end
