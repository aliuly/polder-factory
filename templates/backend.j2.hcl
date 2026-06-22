#
# Configured S3 backend for {{ name }}
#
bucket                      = "{{ obs_tfstate_bucket }}"
{% if key %}key                         = "{{ key }}"{% else %}# key                         = "XXXXX/terraform.tfstate"{% endif %}
region                      = "{{ region }}"
endpoint                    = "https://obs.{{region}}.otc.t-systems.com"
skip_credentials_validation = true
skip_metadata_api_check     = true
skip_region_validation      = true
use_path_style              = true
use_lockfile                = true
