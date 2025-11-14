output "aks_cluster_ids" {
  value = { for k, v in azurerm_kubernetes_cluster.this : k => v.id }
}

output "aks_kubeconfigs" {
  value = { for k, v in azurerm_kubernetes_cluster.this : k => v.kube_config_raw }
  sensitive = true
}
