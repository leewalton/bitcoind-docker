# MIT License
# Copyright (c) 2025 Lee Walton
# See LICENSE file for details

# Docker / Podman container workflow

# Image name and tag
IMAGE_NAME := leewalton/bitcoind
BITCOIN_VERSION := 28.1
FULL_IMAGE := $(IMAGE_NAME):$(BITCOIN_VERSION)

# Detect container engine
CONTAINER := $(shell if command -v podman >/dev/null 2>&1; then echo podman; else echo docker; fi)

# Default build
build:
	$(CONTAINER) build \
		--build-arg BITCOIN_VERSION=$(BITCOIN_VERSION) \
		-t $(FULL_IMAGE) .

# Rebuild from scratch
rebuild:
	$(CONTAINER) build --no-cache \
		--build-arg BITCOIN_VERSION=$(BITCOIN_VERSION) \
		-t $(FULL_IMAGE) .

# Run container for testing
run:
	$(CONTAINER) run -it --rm \
		-v /shared/bitcoin-data:/home/bitcoind/.bitcoin:Z \
		-p 8333:8333 -p 8332:8332 \
		$(FULL_IMAGE)

# Push to Docker Hub / registry
push:
	$(CONTAINER) push $(FULL_IMAGE)

# Remove local image
clean:
	$(CONTAINER) rmi -f $(FULL_IMAGE)
