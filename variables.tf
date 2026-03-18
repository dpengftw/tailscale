variable rg_name {
  type    = string
  default = "wireguard"
}

variable prefix {
  type    = string
  default = "wireguard"
}

variable location {
  type    = string
  description = "The Azure Region in which all resources in this example should be created."
  default = "indonesiacentral"
}

variable user_data_file {
  type    = string
  description = "Path to the cloud-init user data file"
  default = "run.sh.tpl"
}

variable tags {
  description = "Resource tags"
  type        = map(string)
  default = {
    environment : "prod",
    owner : "wireguard",
    creator : "dpeng",
    department : "tech"
  }
}
