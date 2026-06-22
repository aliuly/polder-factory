#
# Export module outputs to files
#
resource "local_file" "agencies" {
  content  = jsonencode(merge(
    { for k, v in module.project_nl : "${v.region}_${k}" => v.agencies },
    { for k, v in module.project_de : "${v.region}_${k}" => v.agencies },
  ))
  filename = "exports/agencies.json"
}

resource "local_file" "manifest" {
  content  = replace(templatefile("./templates/manifest.jsonl", {
      projects = merge(module.project_de, module.project_nl)
  }), "\r", "")
  filename = "exports/manifest.jsonl"
}
