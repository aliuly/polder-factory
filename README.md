# Polder Factory

This repository is used to manage a collection of polders (projects)
within a [t-cloud-public][tc] tenant.

What this does.

1. Sets-up the tenant with:
  * [x] Bucket with KMS to store TF state
  * [x] Creates the agencies:
    * [x] cce_admin_trust - for CCE support
    * [x] EVSAccessKMS - For EVS encryption
    * [ ] cesagency - For Cloud Eye Monitoring
  * [x] Sets up standard tags and roles
  * [x] Set-up a central logging bucket (For CTS event retention)
  * [x] enable central CTS to LTS logging for eu-de and eu-nl
2. Configure projects
  * [x] Create an IAM project
  * [x] Sets-up tags
  * [x] Sets-up groups to access the project
  * [x] Create policies to allow access to buckets with prefix: \
    `{project}--{region}--` \
    note, `_` are silently mapped to `--`.
  * [x] Create OBS encryption key and a policy to allow access to
    it.  For obs+kms to work, this needs to be done at a toplevel
    project.
  * [x] Set-up an encrypted bucket for TF state storage and sample
    backend.hcl
  * [x] Set-up a *NON* encrypted bucket for OBS access logs
3. Initialize projects
  * [x] runs a second stack from Makefile to create project specific
    resources
  * [x] Configure CTS trace forwarding to central-loging bucket and
    to LTS

## How to use this

Typically you would use this on a brand new [t-cloud-public][tc]
tenant.  My recommendation, is to use the default login (via
MyWorkspace) as the first login and create a new **Security Admin**
user.  This user is the main user for this repo.  That leaves the
default login (via MyWorkspace) as the _"break the glass"_ account
for emergencies.

From the **Security Admin**, generate a Permanent Access Key/Secret
Key pair.

## Set-up

Get the Access Key/Secret Key pair from the previous step and
them on the `polder-factory` repo root as:

```bash
# saved as "aksk.env"
export OS_ACCESS_KEY=XXXXXXXXXXXXXXXXXXXX
export OS_SECRET_KEY=XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
#
# The next two are only there to keep OpenTofu happy
#
export OS_USER_DOMAIN_NAME=OTC0000000000XXXXXXXXXX
[ -z "${TF_VAR_domain_id:-}"  ]  && export TF_VAR_domain_id=$(scullery domains | awk '{ print $1 ; exit; }')
```

Run `./bin/pys` to download the python venv installation.

Now, you can use the make command to run different
script utilities.

* `make bootstrap` _REGION=xx-xx_ \
  Initializes things that will be used by OpenTofu.  Like for example
  a tfstate bucket.  Use the _REGION_ variable to select the region
  that will host the bucket.
* `make init`
  Initializes OpenTofu.  It will create the tfstate data and version
  lock files.

Create a project list:

```hcl
projects = {
  demo1 = {
    region = "eu-nl"
    description = "demo1 project in NL"
  }
  demo2 = {
    region = "eu-de"
    description = "demo2 project in DE"
  }
}
```

These are the projects that will be managed by the `polder-factory`.
Other projects will be ignored.

## Operations

* `make plan`
* `make apply`
* `make destroy`

When `apply` is called, it wil create the projects defined in the 
`projects` tf variable.  Since these are IAM projects, they are
scoped per region.  The following groups are created:

* _region_\__project_\_admins -- Full access permissions
* _region_\__project_\_ops -- Allows starting/stopping VMs
* _region_\__project_\_guests -- Read Only access

You must assign these groups to users depending on their roles
in the project.  At least you must assign the admin group to
the role that will be deploying resources.

A OBS bucket is created to save the tfstate.  You can create
a sample configuration with the command:

```bash
make backend PRJ=_prjname_ KEY=sample/terraform.tfstate

```


## Importing Custom Keys

By default, Encryption keys will be created using the HSM.  If you
want to use an _externally_ generated key, you must create it first and
then import it with:

```bash
make import 'ADDR=module.project_de["EXAMPLE"].opentelekomcloud_kms_key_v1.obskey' ID=30d4bc7f-858e-47f6-bc75-2c60038b3520
make import 'ADDR=module.project_nl["EXAMPLE"].opentelekomcloud_kms_key_v1.obskey' ID=a9821244-9594-4224-8d68-936194eeb91f
```
or

```bash
# make import_key SUB=1 ADDR=module.EXAMPLE.opentelekomcloud_kms_key_v1.obskey ID=9fe2710a-3399-473a-85b3-37019fa200b5
```


***

```hcl
module "mymodule" {
  source = "git::https://github.com/myorg/terraform-aws-mymodule.git?ref=v1.0.0"
}
# Load the network module
module "network" {
  source = "git::https://github.com/myorg/cloud-infra-modules.git//modules/vpc?ref=v1.0.0"

  cidr_block = "10.0.0.0/16"
}

# Load the OBS storage module from the same repo
module "storage" {
  source = "git::https://github.com/myorg/cloud-infra-modules.git//modules/obs?ref=v1.0.0"

  bucket_name = "my-shared-assets-bucket"
}
```

## TODO

* Configure IdP federation
* OBS access logs -> Encrypted bucket
* Forward LTS project logs to central log

## Known issues

* Deleting projects doesn't clean-up substack properly.

## Catalogue of Agencies

- asm_admin_trust - Account: op_svc_mcp
- fg_obs_operate - Service: FunctionGraph
- fg_default_agency - Service: FunctionGraph

***


## Email in case break the glass account is used

### 1. Set-up SNM

```hcl
# 1. Create the Notification Topic
resource "opentelekomcloud_smn_topic_v2" "security_alerts" {
  name         = "iam-activity-alerts"
  display_name = "SecOps-Alerts" # Appears as the sender's display name
}

# 2. Subscribe your email address to the Topic
resource "opentelekomcloud_smn_subscription_v2" "email_sub" {
  topic_urn = opentelekomcloud_smn_topic_v2.security_alerts.id
  protocol  = "email"
  endpoint  = "security-team@yourcompany.com" # Target inbox
}
```

### 2. Reference CTS system logs

```hcl
data "opentelekomcloud_lts_groups_v2" "cts_group" {
  group_name = "CTS"
}

data "opentelekomcloud_lts_streams_v2" "cts_stream" {
  group_id    = data.opentelekomcloud_lts_groups_v2.cts_group.id
  stream_name = "system"
}
```

### 3. Define Alert

```hcl
resource "opentelekomcloud_lts_keywords_alarm_v2" "iam_user_alert" {
  alarm_name        = "alert-iam-account-activity"
  alarm_action_rule = "smn"
  smn_topic_urn     = opentelekomcloud_smn_topic_v2.security_alerts.id
  condition_type    = "OR"

  # Look for the exact username string inside the raw CTS JSON payload
  # Matches both API calls and Web Console interactions
  keyword_filters {
    group_id    = data.opentelekomcloud_lts_groups_v2.cts_group.id
    stream_id   = data.opentelekomcloud_lts_streams_v2.cts_stream.id
    keywords    = "\"target-user-name\""
  }

  # Evaluation window: Check every 1 minute
  search_time_range      = 1
  search_time_range_unit = "minute"

  alarm_level = "Major"

  # Trigger when the count of matches is greater than or equal to 1
  alarm_expression = "count >= 1"

  notification_frequency = 0 # 0 means alert immediately every time it happens
}
```

Validation Tips:

* The Keyword Quote Format: Notice the backslashes
  (\"target-user-name\"). Wrapping the username inside literal
  double-quotes inside the filter guarantees LTS searches for the
  precise keyword payload, avoiding false-positive fragments.
* Subscription Confirmation: When you apply this with OpenTofu, the
  OTC platform will instantly dispatch a confirmation email to
  security-team@yourcompany.com. You must click the subscription
  confirmation link inside that initial email before the pipeline
  can successfully deliver the keyword alerts.


  [tc]: https://t-cloud-public.com/en
