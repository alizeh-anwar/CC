output "public_ip" { value = module.compute.public_ip }
output "instance_id" { value = module.compute.instance_id }
output "gitea_url" { value = "https://${module.compute.public_ip}" }
output "bucket_name" { value = module.backup_bucket.bucket_name }
