#
# Create substack files
#
locals {
  main_tf = replace(templatefile("./templates/main.tf", {
    projects = merge(module.project_de, module.project_nl)
    logging_buckets = {
      eu_nl = var.logging.days == 0 ? "" : opentelekomcloud_obs_bucket.eu_nl_bucket_retention[0].bucket
      eu_de = var.logging.days == 0 ? "" : opentelekomcloud_obs_bucket.eu_de_bucket_retention[0].bucket
    }
    prjcfg = var.projects
  }), "\r", "")
  providers_tf = replace(templatefile("./templates/providers.tf", {
    projects = merge(module.project_de, module.project_nl)
  }), "\r", "")
}

resource "local_file" "substack_main" {
  content  = local.main_tf
  filename = "substack/main.gen.tf"
}
resource "local_file" "substack_providers" {
  content  = local.providers_tf
  filename = "substack/providers.gen.tf"
}
