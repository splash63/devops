variable "storage_kms_member" {
  description = "IAM-субъект, от имени которого Terraform работает с объектами."
  type        = string
  default     = null
}

resource "yandex_kms_symmetric_key" "storage" {
  name                = "lamp-storage-key"
  folder_id           = var.folder_id
  default_algorithm   = "AES_256"
  deletion_protection = true
}

resource "yandex_kms_symmetric_key_iam_member" "storage" {
  count = var.storage_kms_member == null ? 0 : 1

  symmetric_key_id = yandex_kms_symmetric_key.storage.id
  role                        = "kms.keys.encrypterDecrypter"
  member                      = var.storage_kms_member
}

output "storage_kms_key_id" {
  value = yandex_kms_symmetric_key.storage.id
}
