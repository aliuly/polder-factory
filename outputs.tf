output "project_ids" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.project_id },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.project_id },
  )
}

output "project_names" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.project_name },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.project_name },
  )
}

output "project_agencies" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.agencies },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.agencies },
  )
}

output "project_bucket_prefixes" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.bucket_prefix },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.bucket_prefix },
  )
}

output "project_obs_key_ids" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.obs_key_id },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.obs_key_id },
  )
}

output "project_obs_logging_buckets" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.obs_logging_bucket_id },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.obs_logging_bucket_id },
  )
}

output "project_tfstate_buckets" {
  value = merge(
    { for k, v in module.project_de : "${v.region}_${k}" => v.obs_tfstate_bucket },
    { for k, v in module.project_nl : "${v.region}_${k}" => v.obs_tfstate_bucket },
  )
}

