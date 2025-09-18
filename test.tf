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

resource "harvester_image" "ubuntu_image" {
  name = "ubuntu-24.04.3"
  namespace = var.namespace

  display_name = "ubuntu-24.04.3-live-server-amd64.iso"
  source_type = "download"
  url = "https://mirror.hashy0917.net/ubuntu-releases/24.04.3/ubuntu-24.04.3-live-server-amd64.iso"

  timeouts {
    create = "30m"
    update = "30m"
  }
}
