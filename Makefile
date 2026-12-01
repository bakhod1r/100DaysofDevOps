.DEFAULT_GOAL := help
.PHONY: help day1 day2 day3 bash1 bash2 bash3 check encrypt decrypt

help: ## Show this help
	@grep -E '^[a-z0-9]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-8s %s\n", $$1, $$2}'

day1: ## Ansible: SERVER=stapp01 NAME=<user>
	@./run.sh 1 '$(SERVER)' '$(NAME)'

day2: ## Ansible: SERVER=stapp01 NAME=<user> DATE=YYYY-MM-DD
	@./run.sh 2 '$(SERVER)' '$(NAME)' '$(DATE)'

day3: ## Ansible: all app servers
	@./run.sh 3

bash1: ## Bash: SERVER=stapp01 NAME=<user>
	@scripts/day1.sh '$(SERVER)' '$(NAME)'

bash2: ## Bash: SERVER=stapp01 NAME=<user> DATE=YYYY-MM-DD
	@scripts/day2.sh '$(SERVER)' '$(NAME)' '$(DATE)'

bash3: ## Bash: all app servers
	@scripts/day3.sh

check: ## Syntax check of scripts and playbooks
	@for f in run.sh scripts/*.sh; do bash -n $$f || exit 1; done
	@for d in Day1 Day2 Day3; do (cd $$d/ansible && ansible-playbook --syntax-check playbook.yml -e target=stapp01) || exit 1; done

encrypt: ## Encrypt .env into secrets.env.vault
	ansible-vault encrypt --output secrets.env.vault .env

decrypt: ## Restore .env from secrets.env.vault (keeps an existing .env)
	@test ! -e .env || { echo ".env already exists"; exit 1; }
	ansible-vault decrypt --output .env secrets.env.vault
	@chmod 600 .env
