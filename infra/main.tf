locals {
  tags = {
    Project   = var.name
    Ephemeral = "true"
    ManagedBy = "terraform"
    Owner     = "alvieirvansyah"
  }
  suffix = random_string.suffix.result
  acr    = azurerm_container_registry.acr
  img    = "${azurerm_container_registry.acr.login_server}/%s:${var.image_tag}"
  pg_url = "postgres://adhadmin:${random_password.pg.result}@${azurerm_postgresql_flexible_server.pg.fqdn}:5432/adh"
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "random_password" "pg" {
  length  = 24
  special = false
}

resource "random_password" "ch" {
  length  = 24
  special = false
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.name}"
  location = var.location
  tags     = local.tags
}

# ---- observability -------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "law" {
  name                = "log-${var.name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30 # the service minimum; the workspace is destroyed with the group
  tags                = local.tags
}

resource "azurerm_application_insights" "ai" {
  name                = "appi-${var.name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  tags                = local.tags
}

# ---- registry ------------------------------------------------------------------------------
resource "azurerm_container_registry" "acr" {
  name                = "acradh${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Basic"
  admin_enabled       = true
  tags                = local.tags
}

# ---- network: the Container Apps environment and the private Postgres share one VNet ---------
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.20.0.0/16"]
  tags                = local.tags
}

resource "azurerm_subnet" "aca" {
  name                 = "snet-aca"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.20.0.0/23"]
  delegation {
    name = "aca"
    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "pg" {
  name                 = "snet-pg"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.20.8.0/24"]
  delegation {
    name = "pg"
    service_delegation {
      name    = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_private_dns_zone" "pg" {
  name                = "adh.private.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "pg" {
  name                  = "pg-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.pg.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  tags                  = local.tags
}

# ---- Azure Database for PostgreSQL (private, smallest size) ----------------------------------
resource "azurerm_postgresql_flexible_server" "pg" {
  name                          = "psql-adh-${local.suffix}"
  location                      = azurerm_resource_group.rg.location
  resource_group_name           = azurerm_resource_group.rg.name
  version                       = "16"
  sku_name                      = "GP_Standard_D2ds_v4"
  storage_mb                    = 32768
  backup_retention_days         = 7 # the service minimum
  geo_redundant_backup_enabled  = false
  administrator_login           = "adhadmin"
  administrator_password        = random_password.pg.result
  delegated_subnet_id           = azurerm_subnet.pg.id
  private_dns_zone_id           = azurerm_private_dns_zone.pg.id
  public_network_access_enabled = false
  zone                          = "1"
  tags                          = local.tags
  depends_on                    = [azurerm_private_dns_zone_virtual_network_link.pg]
}

resource "azurerm_postgresql_flexible_server_database" "adh" {
  name      = "adh"
  server_id = azurerm_postgresql_flexible_server.pg.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

# ---- storage: file share for ClickHouse data, static website for Storybook --------------------
resource "azurerm_storage_account" "st" {
  name                     = "stadh${local.suffix}"
  location                 = azurerm_resource_group.rg.location
  resource_group_name      = azurerm_resource_group.rg.name
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = local.tags
}

resource "azurerm_storage_share" "ch" {
  name               = "clickhouse"
  storage_account_id = azurerm_storage_account.st.id
  quota              = 5
}

resource "azurerm_storage_account_static_website" "sb" {
  storage_account_id = azurerm_storage_account.st.id
  index_document     = "index.html"
}

# ---- container apps ------------------------------------------------------------------------
resource "azurerm_container_app_environment" "env" {
  name                       = "cae-${var.name}"
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  infrastructure_subnet_id   = azurerm_subnet.aca.id
  tags                       = local.tags
}

resource "azurerm_container_app_environment_storage" "ch" {
  name                         = "clickhouse"
  container_app_environment_id = azurerm_container_app_environment.env.id
  account_name                 = azurerm_storage_account.st.name
  share_name                   = azurerm_storage_share.ch.name
  access_key                   = azurerm_storage_account.st.primary_access_key
  access_mode                  = "ReadWrite"
}

# ClickHouse: the upstream image. Table data is on an ephemeral volume (MergeTree renames directories, which SMB refuses);
# the Azure Files share is mounted as user_files and receives CSV exports from the ingest service.
resource "azurerm_container_app" "clickhouse" {
  name                         = "ca-clickhouse"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  tags                         = local.tags

  secret {
    name  = "ch-pass"
    value = random_password.ch.result
  }

  template {
    min_replicas = 1
    max_replicas = 1
    volume {
      name         = "data"
      storage_type = "EmptyDir"
    }
    volume {
      name          = "exports"
      storage_type  = "AzureFile"
      storage_name  = azurerm_container_app_environment_storage.ch.name
      mount_options = "uid=101,gid=101,file_mode=0777,dir_mode=0777,nobrl,mfsymlinks"
    }
    container {
      name   = "clickhouse"
      image  = "docker.io/clickhouse/clickhouse-server:24.8-alpine"
      cpu    = 1.0
      memory = "2Gi"
      env {
        name  = "CLICKHOUSE_USER"
        value = "adh"
      }
      env {
        name        = "CLICKHOUSE_PASSWORD"
        secret_name = "ch-pass"
      }
      env {
        name  = "CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT"
        value = "1"
      }
      env {
        name  = "CLICKHOUSE_DO_NOT_CHOWN" # the SMB share does not support chown
        value = "1"
      }
      volume_mounts {
        name = "data"
        path = "/var/lib/clickhouse"
      }
      volume_mounts {
        name = "exports"
        path = "/var/lib/clickhouse/user_files"
      }
    }
  }

  ingress {
    external_enabled           = false
    allow_insecure_connections = true
    target_port                = 8123
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

# Go ingest service: public so the smoke test can post events; calls ClickHouse and Postgres privately.
resource "azurerm_container_app" "ingest" {
  name                         = "ca-ingest"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  tags                         = local.tags

  registry {
    server               = local.acr.login_server
    username             = local.acr.admin_username
    password_secret_name = "acr-password"
  }
  secret {
    name  = "acr-password"
    value = local.acr.admin_password
  }
  secret {
    name  = "ch-pass"
    value = random_password.ch.result
  }
  secret {
    name  = "pg-url"
    value = "${local.pg_url}?sslmode=require"
  }
  secret {
    name  = "ai-conn"
    value = azurerm_application_insights.ai.connection_string
  }

  template {
    min_replicas = 1
    max_replicas = 1
    container {
      name   = "ingest"
      image  = format(local.img, "adh-ingest")
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name  = "CLICKHOUSE_URL"
        value = "http://ca-clickhouse"
      }
      env {
        name  = "CLICKHOUSE_USER"
        value = "adh"
      }
      env {
        name        = "CLICKHOUSE_PASSWORD"
        secret_name = "ch-pass"
      }
      env {
        name        = "PG_URL"
        secret_name = "pg-url"
      }
      env {
        name        = "APPLICATIONINSIGHTS_CONNECTION_STRING"
        secret_name = "ai-conn"
      }
      env {
        name  = "SEED"
        value = "true"
      }
      env {
        name  = "CLICKHOUSE_EXPORT"
        value = "true"
      }
    }
  }

  ingress {
    external_enabled           = true
    allow_insecure_connections = true # the web app calls it over plain HTTP inside the environment
    target_port                = 8080
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  depends_on = [azurerm_container_app.clickhouse, azurerm_postgresql_flexible_server_database.adh]
}

# Next.js app (dashboard, route handlers, the Vue panel script).
resource "azurerm_container_app" "web" {
  name                         = "ca-web"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  tags                         = local.tags

  registry {
    server               = local.acr.login_server
    username             = local.acr.admin_username
    password_secret_name = "acr-password"
  }
  secret {
    name  = "acr-password"
    value = local.acr.admin_password
  }
  secret {
    name  = "ch-pass"
    value = random_password.ch.result
  }
  secret {
    name  = "pg-url"
    value = local.pg_url
  }

  template {
    min_replicas = 1
    max_replicas = 1
    container {
      name   = "web"
      image  = format(local.img, "adh-web")
      cpu    = 0.5
      memory = "1Gi"
      env {
        name  = "CLICKHOUSE_URL"
        value = "http://ca-clickhouse"
      }
      env {
        name  = "CLICKHOUSE_USER"
        value = "adh"
      }
      env {
        name        = "CLICKHOUSE_PASSWORD"
        secret_name = "ch-pass"
      }
      env {
        name        = "PG_URL"
        secret_name = "pg-url"
      }
      env {
        name  = "PG_SSL"
        value = "true"
      }
      env {
        name  = "INGEST_URL"
        value = "http://ca-ingest"
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = 3000
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  depends_on = [azurerm_container_app.ingest]
}
