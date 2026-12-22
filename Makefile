.DEFAULT_GOAL := build

GO ?= go
UPSTREAM_DIR := envoy-gateway
BINARY_PATH ?= bin/envoy-gateway
GOFLAGS ?= -trimpath
# Upstream builds without cgo (envoy-gateway tools/make/golang.mk).
CGO_ENABLED ?= 0
EG_VERSION := $(shell cat $(UPSTREAM_DIR)/VERSION)
EG_COMMIT ?= $(shell git -C $(UPSTREAM_DIR) rev-parse HEAD 2>/dev/null || echo unknown)
VERSION_PACKAGE := github.com/envoyproxy/gateway/internal/cmd/version
LDFLAGS := -X $(VERSION_PACKAGE).envoyGatewayVersion=$(EG_VERSION) \
	-X $(VERSION_PACKAGE).gitCommitID=$(EG_COMMIT)

.PHONY: build
build: ## Build envoy-gateway from the submodule into bin/, with overlay/fips.go in its main package
	mkdir -p bin
	printf '{"Replace":{"%s":"%s"}}\n' "$(CURDIR)/$(UPSTREAM_DIR)/cmd/envoy-gateway/fips.go" "$(CURDIR)/overlay/fips.go" > bin/overlay.json
	cd $(UPSTREAM_DIR) && CGO_ENABLED=$(CGO_ENABLED) $(GO) build $(GOFLAGS) -overlay "$(CURDIR)/bin/overlay.json" \
		-ldflags "$(LDFLAGS)" -o "$(CURDIR)/$(BINARY_PATH)" ./cmd/envoy-gateway

.PHONY: update-envoy-gateway
update-envoy-gateway: ## Move the submodule and every pin to an upstream release: make update-envoy-gateway VERSION=v1.9.N
	scripts/update-envoy-gateway.sh $(VERSION)
