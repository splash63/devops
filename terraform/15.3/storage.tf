resource "yandex_storage_bucket" "web" {
  bucket_prefix = "lamp-lab-"
  folder_id     = var.folder_id

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.storage.id
        sse_algorithm     = "aws:kms"
      }
    }
  }

  anonymous_access_flags {
    read        = true
    list        = false
    config_read = false
  }

  depends_on = [yandex_kms_symmetric_key_iam_member.storage]
}

resource "yandex_storage_object" "picture" {
  bucket = yandex_storage_bucket.web.bucket
  key    = "lamp.png"
  source = "${path.module}/assets/lamp.png"
  source_hash = sha256(jsonencode([
    filesha256("${path.module}/assets/lamp.png"),
    yandex_kms_symmetric_key.storage.id,
  ]))
  content_type = "image/png"
}

locals {
  picture_url = "https://storage.yandexcloud.net/${yandex_storage_object.picture.bucket}/${yandex_storage_object.picture.key}"
}

output "picture_url" {
  value = local.picture_url
}
