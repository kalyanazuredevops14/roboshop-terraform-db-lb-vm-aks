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

resource "helm_release" "promethues" {
  depends_on = [ null_resource.kube_config, helm_release.traefik_ingress, helm_release.external_dns ]
  name       = "pstack"
  repository = "oci://ghcr.io/prometheus-community/charts/"
  chart      = "kube-prometheus-stack"
  
  values = [
    yamlencode({
      grafana = {
        ingress = {
          enabled          = true
          ingressClassName = "traefik"
          hosts            = ["grafana-${var.env}.kaldevops14.online"]
          path             = "/"
          pathType         = "Prefix"
        }
      }
      prometheus = {
        ingress = {
          enabled          = true
          ingressClassName = "traefik"
          hosts            = ["prometheus-${var.env}.kaldevops14.online"]
          paths            = ["/"]
          pathType         = "Prefix"
        }
                prometheusSpec = {
          additionalScrapeConfigs = [
            {
              job_name = "azure-vms"
              azure_sd_configs = [
                {
                  subscription_id = "d4c25bd1-8616-4fe1-9adb-744c5b1933ec"
                  tenant_id       = "396632f7-adca-488d-bb48-22d93391890f"
                  client_id       = data.azurerm_key_vault_secret.PrometheusClientID.value
                  client_secret   = data.azurerm_key_vault_secret.PrometheusClientPassword.value
                  port            = 9100
                  resource_group  = var.rg_name
                }
              ]
              relabel_configs = [
                {
                  source_labels = ["__meta_azure_machine_name"]
                  target_label  = "instance_name"
                },
                {
                  source_labels = ["__meta_azure_machine_resource_group"]
                  target_label  = "resource_group"
                },
                {
                  source_labels = ["__meta_azure_machine_location"]
                  target_label  = "region"
                }
              ]
            }
          ]
        }
      }
    })
  ]
}

## External DNS Helm chart secret
resource "null_resource" "external-dns-secret" {
  depends_on = [
    null_resource.kube_config
  ]

  provisioner "local-exec" {
    command = <<EOF
echo '{
  "tenantId": "d4c25bd1-8616-4fe1-9adb-744c5b1933ec",
  "subscriptionId": "396632f7-adca-488d-bb48-22d93391890f",
  "resourceGroup": "${var.rg_name}",
  "aadClientId": "${data.azurerm_key_vault_secret.ClientID.value}",
  "aadClientSecret": "${data.azurerm_key_vault_secret.ClientPassword.value}"
}' >/tmp/azure.json
kubectl create secret generic azure-config-file --from-file /tmp/azure.json
EOF
  }

}

resource "helm_release" "external_dns" {
  depends_on = [ null_resource.external-dns-secret ]
  chart      = "external-dns"
  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns"

  values = [
    file("${path.module}/helm-values/external-dns.yml")
  ]
}