variable "project_name" { type = string }
variable "environment" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "public_subnet_id" { type = string }
variable "private_subnet_id" { type = string }
variable "vm_sku" { type = string }
variable "vm_admin_username" { type = string }
variable "vm_admin_password" {
  type      = string
  sensitive = true
}
variable "vmss_instance_count" { type = number }
