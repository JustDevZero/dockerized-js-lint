# docker-js-tools — dockerized eslint + prettier
#
#   make build      build the js-tools image
#   make install    build the image and install jslint/jsfmt into PREFIX
#   make uninstall  remove the installed wrappers
#   make clean      remove the docker image
#   make check      smoke-test the toolchain

IMAGE   := js-tools:latest
PREFIX  ?= $(HOME)/.local/bin
WRAPPERS := jslint jsfmt

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build: ## Build (or rebuild) the docker image
	docker build -t $(IMAGE) .

.PHONY: install
install: build ## Build the image and install wrappers into PREFIX (default ~/.local/bin)
	@mkdir -p "$(PREFIX)"
	@for w in $(WRAPPERS); do \
		install -m 0755 "bin/$$w" "$(PREFIX)/$$w" && echo "installed $(PREFIX)/$$w"; \
	done
	@case ":$$PATH:" in \
		*":$(PREFIX):"*) ;; \
		*) echo "WARNING: $(PREFIX) is not on your PATH" >&2 ;; \
	esac

.PHONY: uninstall
uninstall: ## Remove the installed wrappers from PREFIX
	@for w in $(WRAPPERS); do \
		rm -f "$(PREFIX)/$$w" && echo "removed $(PREFIX)/$$w"; \
	done

.PHONY: clean
clean: ## Remove the docker image
	-docker image rm $(IMAGE)

.PHONY: check
check: ## Smoke-test: print eslint/prettier versions via the wrappers
	@jslint --version
	@jsfmt --version
