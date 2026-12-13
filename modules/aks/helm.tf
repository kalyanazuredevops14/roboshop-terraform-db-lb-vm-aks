resource "null_resource" "kube_config" {
    depends_on = [ azurerm_kubernetes_cluster_node_pool.pool1 ]
    provisioner "local-exec" {
      command = "az aks get-credentials --resource-group denmark-east-rg --name roboshop-${var.env} --overwrite-existing"

    }
}

resource "helm_release" "traefik_ingress" {
  depends_on = [ null_resource.kube_config ]
  name       = "traefik"
  repository = "https://traefik.github.io/charts"
  chart      = "traefik"
}