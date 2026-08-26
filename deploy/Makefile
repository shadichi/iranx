# Makefile for building and deploying Flutter Web app via Docker

OUTPUT ?= ircpwa
PROJECT_ROOT = ..
DEPLOY_PATH = $(PROJECT_ROOT)/deploy
BUILD_PATH = $(PROJECT_ROOT)/build/web

# Github pages related
GITHUB_OUTPUT ?= iranxx
BASE_HREF ?= /$(GITHUB_OUTPUT)/
GITHUB_USER ?= shadichi

help:
	@echo "Available targets:"
	@echo "  make build            - Build Flutter web app"
	@echo "  make docker_build     - Build Docker image for deployment"
	@echo "  make docker_push      - Push Docker image to registry (if configured)"
	@echo "  make dokploy_deploy   - Trigger Dokploy deployment via API"
	@echo "  make clean            - Clean Flutter build files"

clean:
	cd $(PROJECT_ROOT) && flutter clean
	@echo "🧹 Cleaned Flutter build files"

build:
	cd $(PROJECT_ROOT)
	@echo "📦 Getting dependencies..."
	flutter clean
	flutter pub get
	@echo "📦 Building firebase messaging js file..."
	npm install
	npm run build
	@echo "⚙️ Building Flutter web release..."
	flutter build web --wasm --release
	@echo "✅ Build complete: $(BUILD_PATH)"

clean:
	@echo "INFO: Cleaning the project..."
	@cd $(PROJECT_ROOT) && flutter clean
	@echo "SUCCESS: Project cleaned."

install:
	@echo "INFO: Installing dependencies..."
	@cd $(PROJECT_ROOT) && flutter pub get
	@echo "SUCCESS: Dependencies installed."

build: install
	@echo "INFO: Building Flutter web project for production..."
	@cd $(PROJECT_ROOT) && flutter build web --wasm --release --base-href $(BASE_HREF)
	@echo "SUCCESS: Flutter web project built."

# This target pushes your built code to GitHub.
git_deploy: clean install build 
	@echo "INFO: Starting deployment to GitHub Pages..."
	@cd $(PROJECT_ROOT)/build/web && \
	git init && \
	git add . && \
	git commit -m "Deploy Version $(BUILD_VERSION)" && \
	git branch -M main && \
	git remote add origin https://github.com/$(GITHUB_USER)/$(GITHUB_OUTPUT).git && \
	git push -u -f origin main
	@echo "SUCCESS: Pushed built code to GitHub repository."