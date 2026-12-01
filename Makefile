.DEFAULT_GOAL := help
.PHONY: help check encrypt decrypt

help: ## Show this help
	@grep -E '^[a-z0-9%]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-8s %s\n", $$1, $$2}'

# Only the variables you set are passed on, in this order
ARGS = $(if $(SERVER),'$(SERVER)') $(if $(NAME),'$(NAME)') $(if $(DATE),'$(DATE)')

day%: FORCE ## Ansible for day N: [SERVER=stapp01 NAME=<user> DATE=YYYY-MM-DD]
	@scripts/run.sh $* $(ARGS)

bash%: FORCE ## Bash for day N: same variables
	@test -x Day$*/script/script.sh || { echo "No Day$*/script/script.sh" >&2; exit 1; }
	@Day$*/script/script.sh $(ARGS)

# Always rebuild: pattern rules cannot be .PHONY, and day1 matches Day1/ on macOS
FORCE:

check: ## Syntax check of scripts and playbooks
	@for f in scripts/*.sh Day*/script/script.sh; do bash -n $$f || exit 1; done
	@for d in Day*/ansible; do (cd $$d && ansible-playbook --syntax-check playbook.yml -e target=stapp01) || exit 1; done

encrypt: ## Encrypt .env into secrets.env.vault
	ansible-vault encrypt --output secrets.env.vault .env

decrypt: ## Restore .env from secrets.env.vault (keeps an existing .env)
	@test ! -e .env || { echo ".env already exists"; exit 1; }
	ansible-vault decrypt --output .env secrets.env.vault
	@chmod 600 .env
