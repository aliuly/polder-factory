%{ if false }
#
# Template for substack providers
#
%{ endif }
#

%{ for key,val in projects }
provider "opentelekomcloud" {
  alias       = "${key}"
  tenant_name = "${val.region}_${key}"
  auth_url    = "https://iam.${val.region}.otc.t-systems.com/v3"
}
%{ endfor }

provider "opentelekomcloud" {
  alias       = "eu_nl"
  tenant_name = "eu-nl"
  region = "eu-nl"
  auth_url    = "https://iam.eu-nl.otc.t-systems.com/v3"
}

provider "opentelekomcloud" {
  alias       = "eu_de"
  tenant_name = "eu-de"
  region = "eu-de"
  auth_url    = "https://iam.eu-de.otc.t-systems.com/v3"
}
