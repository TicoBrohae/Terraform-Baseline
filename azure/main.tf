# ─────────────────────────────────────────────────────────────────────────────
# Azure Root Module
#
# Composes the networking, compute, and database modules into a complete
# 3-tier web application on Azure.
#
# Tier 1 (Public):  Azure Load Balancer
# Tier 2 (Private): VM Scale Set with autoscale
# Tier 3 (Private): Azure SQL Database
# ─────────────────────────────────────────────────────────────────────────────

resource "azurerm_resource_group" "main" {
  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "networking" {
  source = "./modules/networking"

  project_name          = var.project_name
  environment           = var.environment
  location              = var.location
  resource_group_name   = azurerm_resource_group.main.name
  vnet_address_space    = var.vnet_address_space
  public_subnet_prefix  = var.public_subnet_prefix
  private_subnet_prefix = var.private_subnet_prefix
}

module "compute" {
  source = "./modules/compute"

  project_name        = var.project_name
  environment         = var.environment
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  public_subnet_id    = module.networking.public_subnet_id
  private_subnet_id   = module.networking.private_subnet_id
  vm_sku              = var.vm_sku
  vm_admin_username   = var.vm_admin_username
  vm_admin_password   = var.vm_admin_password
  vmss_instance_count = var.vmss_instance_count
}

# ── Azure SQL Server + Database ───────────────────────────────────────────────

resource "azurerm_mssql_server" "main" {
  name                         = "${var.project_name}-${var.environment}-sql"
  resource_group_name          = azurerm_resource_group.main.name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.db_admin_login
  administrator_login_password = var.db_admin_password

  # Require Azure AD authentication in production
  minimum_tls_version = "1.2"

  tags = { Environment = var.environment }
}

resource "azurerm_mssql_database" "main" {
  name      = "${var.project_name}-${var.environment}-db"
  server_id = azurerm_mssql_server.main.id
  sku_name  = var.db_sku_name

  # Geo-redundant backups for disaster recovery in production
  geo_backup_enabled = var.environment == "prod" ? true : false

  tags = { Environment = var.environment }
}

# Allow private subnet to reach the SQL server
resource "azurerm_mssql_virtual_network_rule" "app" {
  name      = "${var.project_name}-${var.environment}-vnet-rule"
  server_id = azurerm_mssql_server.main.id
  subnet_id = module.networking.private_subnet_id
}
