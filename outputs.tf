output "communication_service_primary_connection_string" {
  description = "The primary connection string of the Communication Service"
  value       = azurerm_communication_service.email.primary_connection_string
  sensitive   = true
}

output "communication_service_secondary_connection_string" {
  value     = azurerm_communication_service.email.secondary_connection_string
  sensitive = true
}

output "communication_service_hostname" {
  description = "The hostname (endpoint) of the Communication Service"
  value       = azurerm_communication_service.email.hostname
}

output "virtual_machine_public_ip" {
  description = "The public IP address of the virtual machine"
  value       = azurerm_public_ip.pip.ip_address
}

