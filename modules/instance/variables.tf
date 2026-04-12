variable "service_name" {
    type = string
}

variable "limit_cpu" {
    default = 1
    type = number
}

variable "limit_memory" {
    default = "1GiB"
    type = string
}

variable "network_cidr" {
    type = string
    #default = "10.150.1.1/24"
}

variable "file_cloud_config" {
    type = string
    #default = templatefile("../cloud-config.txt", {ssh_pubkey=file("./id_rsa.pub")})
    #default = "../cloud-config.txt"
}

variable "image_name" {
    type = string
}

variable "number_instance" {
    type = number
}

variable "ssh_key" {
  type = string
}