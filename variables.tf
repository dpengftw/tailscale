variable rg_name {
  type    = string
  default = "tailscale"
}

variable prefix {
  type    = string
  default = "tailscale"
}

variable location {
  type        = string
  description = "The Azure Region in which all resources in this example should be created."
  default     = "eastasia"
}

variable vm_size {
  type        = string
  description = "Size of the virtual machine"
  default     = "Standard_B1s"
}

variable user_data_file {
  type        = string
  description = "Path to the cloud-init user data file"
  default     = "run.sh.tpl"
}

variable tailscale_auth_key {
  type        = string
  description = "Tailscale auth key for node authentication"
  sensitive   = true
}

variable tags {
  description = "Resource tags"
  type        = map(string)
  default     = {
    environment : "prod",
    owner : "tailscale",
    creator : "dpeng",
    department : "tech"
  }
}
