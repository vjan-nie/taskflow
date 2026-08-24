# TaskFlow — developer entrypoints.
#
# Every command below is the *only* supported way to run that action, so that
# the README never drifts from what actually works. Run `make` for the list.

.DEFAULT_GOAL := help
SHELL := /bin/bash

BACKEND   := backend
FRONTEND  := frontend
VENV      := $(BACKEND)/.venv
PIP       := $(VENV)/bin/pip
PYTEST    := $(VENV)/bin/pytest
RUFF      := $(VENV)/bin/ruff
UVICORN   := $(VENV)/bin/uvicorn

API_PORT ?= 8000
WEB_PORT ?= 5173

.PHONY: help install dev api web lint format typecheck test test-backend \
        test-frontend check clean

help: ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

# --- setup -------------------------------------------------------------------

$(VENV): $(BACKEND)/requirements.txt $(BACKEND)/requirements-dev.txt
	python3 -m venv $(VENV)
	$(PIP) install --upgrade pip
	$(PIP) install -r $(BACKEND)/requirements.txt -r $(BACKEND)/requirements-dev.txt
	@touch $(VENV)

$(FRONTEND)/node_modules: $(FRONTEND)/package.json
	cd $(FRONTEND) && npm install
	@touch $(FRONTEND)/node_modules

install: $(VENV) $(FRONTEND)/node_modules ## Install backend and frontend dependencies

# --- run ---------------------------------------------------------------------

api: $(VENV) ## Run the API only (http://127.0.0.1:8000)
	cd $(BACKEND) && .venv/bin/uvicorn app.main:app --reload --port $(API_PORT)

web: $(FRONTEND)/node_modules ## Run the web dev server only (http://localhost:5173)
	cd $(FRONTEND) && npm run dev -- --port $(WEB_PORT)

dev: install ## Run API and web together; Ctrl-C stops both
	@trap 'kill 0' EXIT INT TERM; \
	$(MAKE) api & \
	$(MAKE) web & \
	wait

# --- quality -----------------------------------------------------------------

lint: $(VENV) $(FRONTEND)/node_modules ## Lint backend (ruff) and frontend (eslint)
	$(RUFF) check $(BACKEND)
	cd $(FRONTEND) && npm run lint

format: $(VENV) ## Auto-format the backend and fix what ruff can fix
	$(RUFF) format $(BACKEND)
	$(RUFF) check --fix $(BACKEND)

typecheck: $(FRONTEND)/node_modules ## Type-check the frontend without emitting output
	cd $(FRONTEND) && npx tsc --noEmit

test-backend: $(VENV) ## Run backend tests
	cd $(BACKEND) && .venv/bin/pytest -q

test-frontend: $(FRONTEND)/node_modules ## Run frontend tests
	cd $(FRONTEND) && npm test --if-present

test: test-backend test-frontend ## Run all tests

check: lint typecheck test ## Everything CI runs — green here means green in CI

# --- housekeeping ------------------------------------------------------------

clean: ## Remove virtualenv, node_modules, build output and caches
	rm -rf $(VENV) $(FRONTEND)/node_modules $(FRONTEND)/dist
	find . -type d -name __pycache__ -prune -exec rm -rf {} +
	find . -type d -name .pytest_cache -prune -exec rm -rf {} +
	find . -type d -name .ruff_cache -prune -exec rm -rf {} +