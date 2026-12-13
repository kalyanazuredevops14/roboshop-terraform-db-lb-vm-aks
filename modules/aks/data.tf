data "azurerm_key_vault_secret" "ClientID" {
  name = "externalDnsAppId"
  key_vault_id = "/subscriptions/396632f7-adca-488d-bb48-22d93391890f/resourceGroups/denmark-east-rg/providers/Microsoft.KeyVault/vaults/roboshop"

}

data "azurerm_key_vault_secret" "ClientPassword" {
  name = "externalDnsPassword"
  key_vault_id = "/subscriptions/396632f7-adca-488d-bb48-22d93391890f/resourceGroups/denmark-east-rg/providers/Microsoft.KeyVault/vaults/roboshop"
}

data "azurerm_key_vault_secret" "PrometheusClientID" {
  name = "PrometheusClientID"
  key_vault_id = "/subscriptions/396632f7-adca-488d-bb48-22d93391890f/resourceGroups/denmark-east-rg/providers/Microsoft.KeyVault/vaults/roboshop"

}

data "azurerm_key_vault_secret" "PrometheusClientPassword" {
  name = "PrometheusClientPassword"
  key_vault_id = "/subscriptions/396632f7-adca-488d-bb48-22d93391890f/resourceGroups/denmark-east-rg/providers/Microsoft.KeyVault/vaults/roboshop"
}