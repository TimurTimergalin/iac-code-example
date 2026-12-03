resource "yandex_storage_bucket" "state" {
  bucket        = var.bucket_name
  folder_id     = var.folder_id
  force_destroy = true
}

output "bucket" {
  value = yandex_storage_bucket.state.bucket
}
