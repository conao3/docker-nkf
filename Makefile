DOCKER ?= docker
IMAGE ?= conao3/nkf
TAG ?= latest

.PHONY: build test push

build: Dockerfile
	"$(DOCKER)" build -t "$(IMAGE):$(TAG)" .

test: build
	DOCKER="$(DOCKER)" sh tests/smoke.sh "$(IMAGE):$(TAG)"

push: build
	"$(DOCKER)" push "$(IMAGE):$(TAG)"
