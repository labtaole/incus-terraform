terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "1.0.2"
    }
    local = {
      source  = "hashicorp/local"
      version = "2.8.0"
    }
  }
}

provider "incus" {
  # Configuration options
}

provider "local" {
  # Configuration options
}

resource "incus_network" "new_default" {
  name = "network_default"

  config = {
    "ipv4.address" = "10.150.19.1/24"
    "ipv4.nat"     = "true"
    "ipv6.address" = "none"
  }
}

resource "incus_storage_pool" "new_default" {
  name   = "pool_default"
  driver = "dir"
}

resource "incus_profile" "new_default" {
  name = "profile-default"
  
  config = {
    "boot.autostart" = true
    "limits.cpu"     = 2
    "limits.memory"  = "1GiB"
  }

  device {
    name = "eth1"
    type = "nic"
  
    properties = {
        nictype = "bridged"
        parent  = incus_network.new_default.name
    }
  }

  device {
    type = "disk"
    name = "storage"

    properties = {
      pool = incus_storage_pool.new_default.name
      path = "/"
      size = "10GiB"
    }
  }
}


#resource "incus_instance" "test1" {
#  name      = "test1"
#  image     = "debian-13-vm"
#  type      = "virtual-machine"
#  profiles  = ["${incus_profile.new_default.name}"]
#  
#  config = {
#    "cloud-init.user-data" = templatefile("./cloud-config.txt", {
#        ssh_pubkey=file("./id_rsa.pub")
#        })
#  }
#
# wait_for {
#    type = "ipv4"
#  }
#}

#output "ip_vm" {
#    value = incus_instance.test1.ipv4_address
#}

#resource "local_file" "ssh_config" {
#  filename = "${path.module}/ssh_config"
#  content  = <<-EOT
#    Host ${incus_instance.test1.name}
#      HostName ${incus_instance.test1.ipv4_address}
#      User u1
#      IdentityFile ${abspath(path.module)}/id_rsa
#      StrictHostKeyChecking no
#      UserKnownHostsFile /dev/null
#  EOT
#}

#resource "incus_profile" "web_service" {
#  name = "profile-web-service"
#  
#  config = {
#    "boot.autostart" = true
#    "limits.cpu"     = 1
#    "limits.memory"  = "256MiB"
#    "cloud-init.user-data" = templatefile("/incus-terraform/cloud-config-web.txt", {ssh_pubkey=file("/incus-terraform/id_rsa.pub")})
#  }
#
#  device {
#    name = "eth1"
#    type = "nic"
#  
#    properties = {
#        nictype = "bridged"
#        parent  = incus_network.new_default.name
#    }
#  }
#
#  device {
#    type = "disk"
#    name = "storage"
#
#    properties = {
#      pool = incus_storage_pool.new_default.name
#      path = "/"
#      size = "10GiB"
#    }
#  }
#}

#resource "incus_instance" "web_service" {
#  count     = 1
#  name      = "intance-web-${count.index}"
#  #type      = "virtual-machine"
#  profiles  = ["${incus_profile.web_service.name}"]
#  image     = "debian-13-con"
#  #config = {
#  #  "cloud-init.user-data" = templatefile("./cloud-config.txt", {
#  #      ssh_pubkey=file("./id_rsa.pub")
#  #      })
#  #}
#  wait_for {
#    type = "ipv4"
#  }
#}

locals {
  servers = {
    "web" = { 
      cpu = 1, memory = "256MiB",
      network_cidr = "10.150.1.1/28", 
      file_cloud_config = "./cloud-config-web.txt"
      ssh_key = "./id_rsa.pub"
      image_name = "debian-13-con"
      number_instance = 3
    }
  }
  #servers = {
  #  "web-01" = { 
  #    cpu = 1, memory = "256MiB",
  #    network = incus_network.new_default.name, 
  #    storage = incus_storage_pool.new_default.name,
  #    file_cloud_config = "/incus-terraform/cloud-config-web.txt"
  #  }
  #  "web-02" = { 
  #    cpu = 1, memory = "256MiB",
  #    network = incus_network.new_default.name, 
  #    storage = incus_storage_pool.new_default.name,
  #    file_cloud_config = "/incus-terraform/cloud-config-web.txt"
  #  }
  #}
}

module "web-service" {
  source            = "./modules/instance"
  for_each          = local.servers
  service_name      = each.key
  limit_cpu         = each.value.cpu
  limit_memory      = each.value.memory
  network_cidr      = each.value.network_cidr
  file_cloud_config = each.value.file_cloud_config
  image_name        = each.value.image_name
  number_instance   = each.value.number_instance
  ssh_key           = each.value.ssh_key
  
}

#resource "local_file" "ssh_config" {
#  filename = "${path.module}/ssh_config"
#  content  = <<-EOT
#  %{ for k in incus_instance.web_service ~}
#    Host ${k.name}
#      HostName ${k.ipv4_address}
#      User u1
#      IdentityFile ${abspath(path.module)}/id_rsa
#      StrictHostKeyChecking no
#      UserKnownHostsFile /dev/null
#  %{ endfor ~}
#  EOT
#}
#
#output "cluster_ips" {
#  value = {
#    for k in incus_instance.web_service : k.name => k.ipv4_address
#  }
#}
# test commit by vs code

