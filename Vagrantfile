Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"
  config.vm.synced_folder ".", "/vagrant", disabled: true

  config.vm.define "web" do |web|
    web.vm.hostname = "ansible-web"
    web.vm.network "private_network", ip: "192.168.56.10"
    web.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true
    web.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-course-web"
      vb.memory = 2048
      vb.cpus = 2
    end
  end

  config.vm.define "db" do |db|
    db.vm.hostname = "ansible-db"
    db.vm.network "private_network", ip: "192.168.56.11"
    db.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-course-db"
      vb.memory = 2048
      vb.cpus = 2
    end
  end
end
