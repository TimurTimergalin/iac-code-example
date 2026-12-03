variable "folder_id" {
  type = string
}

variable "sa_key_file" {
  type = string
}

variable "bucket_name" {
  type    = string
  default = "timurtimergalin-iac-demo-tfstate"
}

variable "storage_access_key" {
  type      = string
  sensitive = true
}

variable "storage_secret_key" {
  type      = string
  sensitive = true
}
