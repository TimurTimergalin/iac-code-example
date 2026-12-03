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
  service_account_key_file = var.sa_key_file
  folder_id                = var.folder_id
  storage_access_key       = var.storage_access_key
  storage_secret_key       = var.storage_secret_key
}
