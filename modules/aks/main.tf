resource "azurerm_kubernetes_cluster" "example" {
    name                = "roboshop-${var.env}"
    location            = var.rg_location
    resource_group_name = var.rg_name
    dns_prefix          = "roboshop-${var.env}"
    kubernetes_version = "1.35.4"
    sku_tier            = "Free"

    default_node_pool {
        name       = "default"
        node_count = 1
        vm_size    = "Standard_B2s_v2"
        vnet_subnet_id = var.subnet_id
    }

    node_provisioning_profile {
        mode = "Manual"
    }

    network_profile {
        network_policy = "azure"
        network_plugin = "azure"
    }


    identity {
        type = "SystemAssigned"
    }
}

resource "azurerm_role_assignment" "registry" {
  principal_id                     = azurerm_kubernetes_cluster.example.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = "/subscriptions/396632f7-adca-488d-bb48-22d93391890f/resourceGroups/denmark-east-rg/providers/Microsoft.ContainerRegistry/registries/kaldevops14"
  skip_service_principal_aad_check = true
}

resource "azurerm_kubernetes_cluster_node_pool" "pool1" {
  name                  = "pool1"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.example.id
  vm_size               = "Standard_B2s_v2"
  vnet_subnet_id        = var.subnet_id

  node_count           = 1
  auto_scaling_enabled = true
  min_count            = 1
  max_count            = 3

  lifecycle {
    ignore_changes = [upgrade_settings]
  }

}