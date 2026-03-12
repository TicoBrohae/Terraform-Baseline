output "lb_public_ip" {
  description = "Public IP address of the Azure Load Balancer."
  value       = azurerm_public_ip.lb.ip_address
}

output "vmss_id" {
  description = "ID of the VM Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.app.id
}
