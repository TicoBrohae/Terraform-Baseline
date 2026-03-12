output "lb_public_ip" {
  description = "Public IP of the Azure Load Balancer. Use this to access the application."
  value       = module.compute.lb_public_ip
}

output "resource_group_name" {
  description = "Name of the Azure Resource Group."
  value       = azurerm_resource_group.main.name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the Azure SQL Server."
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
  sensitive   = true
}
