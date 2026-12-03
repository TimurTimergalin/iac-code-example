variable "folder_id" {
  type = string
}

variable "zone" {
  type    = string
  default = "ru-central1-a"
}

variable "ssh_public_key" {
  type = string
}

variable "service_account_id" {
  type = string
}
