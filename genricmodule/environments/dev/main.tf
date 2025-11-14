module "rg" {
  source   = "../../modules/resource_group"
  prefix   = var.prefix
  location = var.location
}

module "network" {
  source     = "../../modules/network"
  prefix     = var.prefix
  location   = var.location
  rg_name    = module.rg.name
  vnet_cidr  = var.vnet_cidr
  subnets    = var.subnets
}

module "vm" {
  source         = "../../modules/vm"
  prefix         = var.prefix
  location       = var.location
  rg_name        = module.rg.name
  admin_user     = var.admin_user
  ssh_public_key = var.ssh_public_key
  vms            = {
    "dev-vm1" = {
      subnet_id = module.network.subnet_ids["app-subnet"]
      size      = "Standard_B1s"
    }
    "dev-vm2" = {
      subnet_id = module.network.subnet_ids["db-subnet"]
      size      = "Standard_B2s"
    }
  }
}

module "storage" {
  source           = "../../modules/storage"
  prefix           = var.prefix
  location         = var.location
  rg_name          = module.rg.name
  storage_accounts = var.storage_accounts
}

module "keyvault" {
  source = "../../modules/keyvault"

  default_tags = {
    environment = "dev"
    owner       = "team-devops"
  }

  keyvaults = {
    kv1 = {
      name                       = "dev-keyvault-001"
      location                   = "East US"
      resource_group_name        = "rg-dev"
      sku_name                   = "standard"
      tenant_id                  = "81a12d0b-0093-495d-869a-835d58dc9fad"
      soft_delete_retention_days = 7
      purge_protection_enabled   = false

      access_policies = [
        {
          tenant_id          = "81a12d0b-0093-495d-869a-835d58dc9fad"
         // object_id          = "yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy"
          key_permissions    = ["Get", "List"]
          secret_permissions = ["Get", "Set", "List"]
        }
      ]

      secrets = {
        "app-secret"  = "SuperSecret123"
        "db-password" = "P@ssw0rd!"
      }

      tags = {
        project = "generic-module"
      }
    }
  }
}
module "aks" {
  source = "../../modules/aks"

  default_tags = {
    environment = "dev"
    owner       = "team-devops"
  }

  aks_clusters = {
    aks1 = {
      name                = "dev-aks-01"
      location            = "East US"
      resource_group_name = "rg-dev"
      dns_prefix          = "devaks"
      kubernetes_version  = "1.29.2"

      default_node_pool = {
        name                = "default"
        node_count          = 2
        vm_size             = "Standard_DS2_v2"
        os_disk_size_gb     = 30
        enable_auto_scaling = true
        min_count           = 2
        max_count           = 5
      }

      additional_node_pools = [
        {
          name                = "apps"
          vm_size             = "Standard_DS3_v2"
          node_count          = 2
          enable_auto_scaling = false
          mode                = "User"
        }
      ]

      rbac_enabled   = true
      network_plugin = "azure"
      network_policy = "azure"

      tags = {
        project = "generic-module"
      }
    }
  }
}

module "bastion" {
  source = "../../modules/bastion"

  default_tags = {
    environment = "dev"
    owner       = "team-devops"
  }

  bastions = {
    bastion1 = {
      name                = "dev-bastion-01"
      location            = "East US"
      resource_group_name = "rg-dev"
      public_ip_name      = "pip-bastion-01"
      subnet_id           = module.network.subnet_ids["app-subnet"]  // existing subnet use karo
      copy_paste_enabled  = true
      file_copy_enabled   = false
      ip_connect_enabled  = true
      
      tags = {
        project = "generic-module"
      }
    }
  }
}

module "sql" {
  source = "../../modules/sql"

  default_tags = {
    environment = "dev"
    owner       = "team-devops"
  }

  sql_servers = {
    sqlserver1 = {
      name                         = "dev-sqlserver-001"
      resource_group_name          = "rg-dev"
      location                     = "East US"
      administrator_login          = "sqladmin"
      administrator_login_password = "shree@1234!"
      version                      = "12.0"
      
      databases = {
        "appdb" = {
          collation   = "SQL_Latin1_General_CP1_CI_AS"
          max_size_gb = 250
          sku_name    = "S1"
        }
        "reportdb" = {
          collation   = "SQL_Latin1_General_CP1_CI_AS"
          max_size_gb = 500
          sku_name    = "S2"
        }
      }
      
      firewall_rules = {
        "AllowAzureServices" = {
          start_ip_address = "0.0.0.0"
          end_ip_address   = "0.0.0.0"
        }
        "AllowOffice" = {
          start_ip_address = "203.0.113.0"
          end_ip_address   = "203.0.113.255"
        }
      }
      
      tags = {
        project = "generic-module"
      }
    }
  }
}

// ...existing code...