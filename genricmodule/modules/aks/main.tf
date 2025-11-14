terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=4.0.0"
    }
  }
}

provider "azurerm" {
  features {}
   subscription_id = "9d96148d-a3b7-4254-8194-71f35003800c"
  }

resource "azurerm_kubernetes_cluster" "this" {
  for_each = var.aks_clusters

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  dns_prefix          = each.value.dns_prefix
  kubernetes_version  = lookup(each.value, "kubernetes_version", null)

  default_node_pool {
    name                = try(each.value.default_node_pool.name, "default")
    node_count          = try(each.value.default_node_pool.node_count, 1)
    vm_size             = try(each.value.default_node_pool.vm_size, "Standard_DS2_v2")
    os_disk_size_gb     = try(each.value.default_node_pool.os_disk_size_gb, 30)
    min_count           = try(each.value.default_node_pool.min_count, null)
    max_count           = try(each.value.default_node_pool.max_count, null)
    node_labels         = try(each.value.default_node_pool.node_labels, null)
  }

  identity {
   type = try(lookup(each.value.identity, "type", "SystemAssigned"), "SystemAssigned")

  }

  role_based_access_control_enabled = lookup(each.value, "rbac_enabled", true)

  network_profile {
    network_plugin = lookup(each.value, "network_plugin", "azure")
    network_policy = lookup(each.value, "network_policy", "azure")
  }

  tags = merge(var.default_tags, lookup(each.value, "tags", {}))
}

# Separate resource for additional node pools
resource "azurerm_kubernetes_cluster_node_pool" "additional" {
  for_each = {
    for pool in flatten([
      for cluster_key, cluster in var.aks_clusters : [
        for pool in lookup(cluster, "additional_node_pools", []) : {
          cluster_key = cluster_key
          pool_name   = pool.name
          pool_config = pool
        }
      ]
    ]) : "${pool.cluster_key}-${pool.pool_name}" => pool
  }

  name                  = each.value.pool_config.name
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this[each.value.cluster_key].id
  vm_size              = lookup(each.value.pool_config, "vm_size", "Standard_DS2_v2")
  node_count           = lookup(each.value.pool_config, "node_count", 1)
  //enable_auto_scaling  = lookup(each.value.pool_config, "enable_auto_scaling", false)
  min_count           = lookup(each.value.pool_config, "min_count", null)
  max_count           = lookup(each.value.pool_config, "max_count", null)
  mode                = lookup(each.value.pool_config, "mode", "User")
  os_disk_size_gb     = lookup(each.value.pool_config, "os_disk_size_gb", 30)
  node_labels         = lookup(each.value.pool_config, "node_labels", {})
}