provider "azurerm" {
  features {

  }
}

terraform {
  backend "azurerm" {
  }
}

provider "helm" {
  kubernetes = {
    config_path = "~./kube/config"
  }
}