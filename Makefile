# ==================================================
# ContextCraft Makefile
# ==================================================
# Usage: make <target>
# ==================================================

.PHONY: help dev dev-backend dev-frontend build up down logs test lint format migrate seed clean

# Default target
help: ## Show this help message
	@echo "ContextCraft Development Commands"
	@echo "================================="
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# --------------------------------------------------
# Development
# --------------------------------------------------

dev: ## Start all services in development mode
	docker compose up --build

dev-backend: ## Start only backend + dependencies
	docker compose up --build backend postgres redis

dev-frontend: ## Start only frontend
	cd frontend && npm run dev

# --------------------------------------------------
# Docker
# --------------------------------------------------

build: ## Build all Docker images
	docker compose build

up: ## Start all services in background
	docker compose up -d

down: ## Stop all services
	docker compose down

down-volumes: ## Stop all services and remove volumes
	docker compose down -v

logs: ## Follow logs from all services
	docker compose logs -f

logs-backend: ## Follow backend logs
	docker compose logs -f backend

logs-frontend: ## Follow frontend logs
	docker compose logs -f frontend

# --------------------------------------------------
# Database
# --------------------------------------------------

migrate: ## Run database migrations
	docker compose exec backend alembic upgrade head

migrate-create: ## Create a new migration (usage: make migrate-create MSG="description")
	docker compose exec backend alembic revision --autogenerate -m "$(MSG)"

migrate-rollback: ## Rollback last migration
	docker compose exec backend alembic downgrade -1

# --------------------------------------------------
# Testing
# --------------------------------------------------

test: ## Run all tests
	docker compose exec backend python -m pytest tests/ -v --tb=short

test-cov: ## Run tests with coverage report
	docker compose exec backend python -m pytest tests/ -v --tb=short --cov=app --cov-report=term-missing --cov-report=html

test-unit: ## Run unit tests only
	docker compose exec backend python -m pytest tests/unit/ -v --tb=short

test-integration: ## Run integration tests only
	docker compose exec backend python -m pytest tests/integration/ -v --tb=short

# --------------------------------------------------
# Code Quality
# --------------------------------------------------

lint: ## Run linters (ruff + mypy)
	cd backend && python -m ruff check app/ tests/
	cd backend && python -m mypy app/ --ignore-missing-imports

lint-fix: ## Auto-fix linting issues
	cd backend && python -m ruff check app/ tests/ --fix

format: ## Format code (ruff format)
	cd backend && python -m ruff format app/ tests/

format-check: ## Check code formatting without fixing
	cd backend && python -m ruff format app/ tests/ --check

lint-frontend: ## Lint frontend code
	cd frontend && npm run lint

# --------------------------------------------------
# Utilities
# --------------------------------------------------

shell: ## Open a shell in the backend container
	docker compose exec backend /bin/bash

dbshell: ## Open psql shell
	docker compose exec postgres psql -U contextcraft -d contextcraft

redis-cli: ## Open redis-cli
	docker compose exec redis redis-cli

clean: ## Remove all build artifacts and caches
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .pytest_cache -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .mypy_cache -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .ruff_cache -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name node_modules -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name dist -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete 2>/dev/null || true

install-backend: ## Install backend dependencies locally
	cd backend && pip install -e ".[dev]"

install-frontend: ## Install frontend dependencies locally
	cd frontend && npm install
