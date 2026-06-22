REGION = eu-de

.PHONY: help bootstrap init plan apply destroy import state-rm

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' Makefile | sort | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-30s\033[0m %s\n", $$1, $$2}'

bootstrap: backend.hcl substack/backend.hcl ## Perform bootstrap for the polder factory Use REGION=xx-xx to select a region.

init:  ## OpenTofu init
	bin/tf --no-auto init $(O)

plan:	## OpenTofu plan
	bin/tf --no-auto plan $(O)

apply: ## OpenTofu apply
	@echo RUN APPLY 1>&2
	@agfile=exports/agencies.json ; \
	AG1=$$([ -f "$$agfile"  ] && stat -c "%Y" "$$agfile" || echo 0) ; \
	bin/tf --no-auto apply \
			$$([ x"$(AUTO)" = x"APPROVE" ] && echo "-auto-approve") \
			$(O) ; \
	AG2=$$([ -f "$$agfile"  ] && stat -c "%Y" "$$agfile" || echo 0) ; \
	[ "$$AG1" -eq "$$AG2" ] || bin/ag_apply "$$agfile" ; \
	:
	make substacks

substacks: substack/.terraform.lock.hcl
	@. ./bin/loadenv.sh ; cd substack ; run tofu apply \
			$$([ x"$(AUTO)" = x"APPROVE" ] && echo "-auto-approve") \

destroy: ## OpenTofu destroy
	bin/tf --no-auto destroy \
			$$([ x"$(AUTO)" = x"APPROVE" ] && echo "-auto-approve") \
			$(O)

backend.hcl:
	bin/bootstrap --region=$(REGION)

substack/backend.hcl: backend.hcl
	sed -e s'!key[ \t]*=[ \t]*.".*"!key = "tenant-substack/terraform.tfstate"!' $^ > $@

substack/.terraform.lock.hcl: substack/providers.gen.tf
	@. ./bin/loadenv.sh ; cd substack ; run tofu init --backend-config=backend.hcl
	[ -f "$@" ] && touch "$@"

import: ## Import Resource. Provide ADDR and ID, Use SUB=1 to import to substack.
	@[ -z "$(ADDR)" ] && echo "Must provide ADDR value" 1>&2 || :
	@[ -z "$(ID)" ] && echo "Must provide ID value" 1>&2 || :
	@[ -n "$(ADDR)" ] && [ -n "$(ID)" ]
	[ -z "$(SUB)" ] && bin/tf --no-auto import '$(ADDR)' '$(ID)' || \
		( . ./bin/loadenv.sh ; cd substack ; tofu import '$(ADDR)' '$(ID)' )

state-rm: ## Remove Resource. Provide ADDR.  Use SUB=1 to import to substack
	@[ -z "$(ADDR)" ] && { echo "Must provide ADDR value" 1>&2 ; exit 1; } || :
	[ -z "$(SUB)" ] && bin/tf --no-auto state rm '$(ADDR)' || \
		( . ./bin/loadenv.sh ; cd substack ; tofu state rm '$(ADDR)' )


backend: ## Generate a backend.hcl file for an specific project PRJ=.  An optional KEY= can be provided.
	@[ -z "$(PRJ)" ] && { echo "Must provide PRJ value" 1>&2 ; exit 1 ; } || :
	@set -x ;t=$$(mktemp) ; trap "rm -f $$t" EXIT ; \
		jq --arg match "$(PRJ)" 'select(.name == $$match)' exports/manifest.jsonl > "$$t" ; \
		[ -s "$$t" ] || exit 1 ; \
		bin/pys jinja2 -f json -D 'key=$(KEY)' templates/backend.j2.hcl "$$t"




#~ try:
