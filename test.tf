terraform {
  required_providers { 
    harvester = {
      source = "harvester/harvester"
      version = "1.6.0"
    }
  }
}

provider "harvester" {
  kubeconfig = "./local.yaml"
  kubecontext = "local"
}

variable "namespace" {
  type = string
  default = "default"
}

resource "harvester_virtualmachine" "ubuntu24" {
  name = "ubuntu24"
  namespace = var.namespace
  restart_after_update = true

  description = "test ubuntu vm"

  cpu = 2
  memory = "4Gi"

  efi = true
  secure_boot = true

  run_strategy = "RerunOnFailure"
  hostname = "ubuntu24"
  machine_type = "q35"

  # ssh_keys = [
  #   harvester_ssh_key.mysshkey.id
  # ]

  network_interface {
    name = "nic-1"
    wait_for_lease = true
    type = "bridge"
  }

  disk {
    name = "rootdisk"
    type = "disk"
    size = "32Gi"
    bus = "virtio"
    boot_order = 1

    image = harvester_image.ubuntu_image.id
    auto_delete = true
  }

  cloudinit {
    user_data_secret_name = harvester_cloudinit_secret.cloud-config-ubuntu24.name
  }
}

resource "harvester_image" "ubuntu_image" {
  name = "ubuntu-24.04"
  namespace = var.namespace

  display_name = "ubuntu-24.04-server-cloudimg-amd64.img"
  source_type = "download"
  url = "https://mirror.hashy0917.net/ubuntu-cloud-images/releases/24.04/release-20250805/ubuntu-24.04-server-cloudimg-amd64.img"

  timeouts {
    create = "30m"
    update = "30m"
  }
}

# resource "harvester_ssh_key" "mysshkey" {
#   name = "mysshkey"
#   namespace = var.namespace
#
#   public_key = "https://github.com/IrasOksaras.keys"
# }

resource "harvester_cloudinit_secret" "cloud-config-ubuntu24" {
  name = "cloud-config-ubuntu24"
  namespace = var.namespace

  # depends_on =[
  #   harvester_ssh_key.mysshkey
  # ]

  user_data = <<-EOF
    #cloud-config
    package_update: true
    packages:
      - nginx
      - curl

    runcmd:
      - systemctl enable nginx
      - systemctl start nginx
      - echo "<h1>Hello from Nginx on Harvester!</h1>" > /var/www/html/index.html
      - ufw allow "Nginx Full"
      - ufw --force enable
  EOF
}
