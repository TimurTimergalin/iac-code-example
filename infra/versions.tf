terraform {
  required_version = ">= 1.12.1, < 1.13.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "0.127.0"
    }
  }
}

provider "yandex" {
  service_account_key_file = "${path.module}/yc-sa-key.json"
  folder_id                = var.folder_id
  zone                     = var.zone
}
