terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "1.0.2"
    }
  }
}

resource "incus_network" "service" {
  name = "network-${var.service_name}"

  config = {
    "ipv4.address" = var.network_cidr
    "ipv4.nat"     = "true"
    "ipv6.address" = "none"
  }
}

resource "incus_storage_pool" "service" {
  name   = "storage-pool-${var.service_name}"
  driver = "dir"
}

resource "incus_profile" "service" {
  name = "profile-${var.service_name}"
  
  config = {
    "boot.autostart" = true
    "limits.cpu"     = var.limit_cpu
    "limits.memory"  = var.limit_memory
    "cloud-init.user-data" = templatefile(var.file_cloud_config, {ssh_pubkey=file("/incus-terraform/id_rsa.pub")})
  }

  device {
    name = "eth1"
    type = "nic"
  
    properties = {
        nictype = "bridged"
        parent  = incus_network.service.name
    }
  }

  device {
    type = "disk"
    name = "storage"

    properties = {
      pool = incus_storage_pool.service.name
      path = "/"
      size = "10GiB"
    }
  }
}


resource "incus_instance" "service" {
  count     = var.number_instance
  name      = "intance-${var.service_name}-${count.index}"
  #type      = "virtual-machine"
  profiles  = ["${incus_profile.service.name}"]
  image     = "debian-13-con"
  #config = {
  #  "cloud-init.user-data" = templatefile("./cloud-config.txt", {
  #      ssh_pubkey=file("./id_rsa.pub")
  #      })
  #}

 wait_for {
    type = "ipv4"
  }
}