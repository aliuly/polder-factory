%{ if false }
#
# Template for substack environment
#
%{ endif }
#

%{ for key,val in projects }
module "${key}" {
  # ${jsonencode(val)}
  source = "../modules/substack"

  name = "${val.project_name}"
  region = "${val.region}"
  basename = "${key}"
  bucket_prefix = "${val.bucket_prefix}"
  project_id =  "${val.project_id}"
  obs_key_id = "${val.obs_key_id}"
  logging_bucket = "%{if val.region == "eu-nl"
  }${logging_buckets.eu_nl}%{
    else
  }${logging_buckets.eu_de}%{
    endif
  }"
  logging = ${jsonencode(prjcfg[key].logging)}

  providers = {
  	opentelekomcloud = opentelekomcloud.${key}
  	opentelekomcloud.top_level = opentelekomcloud.${replace(val.region, "-", "_")}
  }
}
%{ endfor }
