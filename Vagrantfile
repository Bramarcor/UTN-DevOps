# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|

  # Compatibilidad con el plugin vagrant-vbguest instalado de la unidad 1.
  # Sin esto, el plugin intenta actualizar las Guest Additions y falla con Vagrant 2.4.
  if Vagrant.has_plugin?("vagrant-vbguest")
    config.vbguest.auto_update = false
  end

  # Imagen por defecto
  box = 'ubuntu/jammy64'

  # En macOS con Apple Silicon hace falta otra imagen
  if Vagrant::Util::Platform::architecture == 'arm64'
    box = 'bento/ubuntu-22.04'
  end

  config.vm.box = box
  config.vm.box_download_insecure = true
  config.vm.hostname = "utn-devops"
  config.vm.boot_timeout = 1800

  # Aplicacion (contenedor Docker) en el puerto 8080 de la VM -> 8085 del host
  config.vm.network "forwarded_port", guest: 8080, host: 8085

  # Directorio del proyecto -> /vagrant dentro de la VM
  config.vm.synced_folder ".", "/vagrant"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "utn-devops-unidad-2"
    vb.memory = "2048"
    vb.cpus = 2
  end

  config.vm.provider "vmware_desktop" do |vm|
    vm.memory = "2048"
    vm.cpus = 2
  end

  # Copia el Dockerfile a la VM por SSH, sin depender de la carpeta compartida
  config.vm.provision "file", source: "Dockerfile", destination: "/tmp/Dockerfile"

  # Limpieza de la unidad 1 + instalacion de Docker + deploy de la aplicacion
  config.vm.provision "shell", name: "unidad-2-docker", path: "provision/unidad-2-docker.sh"
end
