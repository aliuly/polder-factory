#!/bin/sh
set -euf ; ( set -o pipefail 2>/dev/null ) && set -o pipefail
[ -d bin ] && export PATH="$PATH:$(readlink -f bin)"
for e in $(
  for SH in .sh ""
  do
    find . -mindepth 1 -maxdepth 1 '(' -name ".*.env$SH" -o -name "*.env$SH" ')'
  done
) ;
do
 . "$e"
 unset e
done

run() { set -x ;   "$@" ; }

region=$(echo "${OS_PROJECT_NAME:=eu-de}" | cut -d_ -f1)
#~ [ -z "${OS_REGION_NAME:-}" ] && export OS_REGION_NAME=$region
[ -z "${OS_AUTH_URL:-}" ] && export OS_AUTH_URL="https://iam.$region.otc.t-systems.com/v3"
#~ export TF_VAR_region=$region

# TODO: if username/password or token authentication, try to get temp
# AK/SK so we can use the S3 backend.
auto_aws_creds=false
if [ -n "${OS_ACCESS_KEY:-}" ] && [ -z "${AWS_ACCESS_KEY_ID:-}" ] ; then
  export AWS_ACCESS_KEY_ID="$OS_ACCESS_KEY"
  auto_aws_creds=true
fi
if [ -n "${OS_SECRET_KEY:-}" ] && [ -z "${AWS_SECRET_ACCESS_KEY:-}" ] ; then
  export AWS_SECRET_ACCESS_KEY="$OS_SECRET_KEY"
  auto_aws_creds=true
fi

$auto_aws_creds && [ -n "${OS_SECURITY_TOKEN:-}" ] \
        && [ -z "${AWS_SESSION_TOKEN:-}" ] \
        && export AWS_SESSION_TOKEN="$OS_SECURITY_TOKEN"
:

