# =============================================================================
#  Darash - Church Management 2.4.0  |  operator shortcuts
#  Run 'make' to see the available targets.
# =============================================================================
SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help setup init up down restart logs ps health verify backup restore upgrade shell psql

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

setup: ## Create .env, load the image, start the containers
	./scripts/setup.sh

init: ## Create the database, install the module, set the admin password
	./scripts/init.sh

up: ## Start the stack
	docker compose up -d

down: ## Stop the stack (data is kept)
	docker compose down

restart: ## Restart the web container
	docker compose restart web

logs: ## Follow the web log
	docker compose logs -f --tail=100 web

ps: ## Container status
	docker compose ps

health: ## Quick health report
	./scripts/healthcheck.sh

verify: ## Prove the image has no .py/.pyc (compiled release)
	./scripts/verify-image.sh

backup: ## Dump database + filestore into ./backups
	./scripts/backup.sh

restore: ## Restore a backup (interactive, destructive)
	@echo "usage: ./scripts/restore.sh backups/db-....dump.gz backups/filestore-....tar.gz"
	@false

upgrade: ## Backup, stop web, upgrade the module, start web
	./scripts/upgrade.sh

shell: ## Odoo shell (Python REPL with 'env')
	@set -a; . ./.env; set +a; \
	docker compose run --rm -T web odoo shell -d $$DB_NAME --no-http

psql: ## PostgreSQL prompt
	@set -a; . ./.env; set +a; \
	docker compose exec db psql -U $$DB_USER -d $$DB_NAME
