# Makefile for terraform-ws1-platform
#
# One-shot developer setup: build & install the sibling
# terraform-provider-uem plugin and write/expand dev.tfrc with an absolute
# plugin path Terraform can read.
#
# Cross-platform: macOS, Linux, and Windows Git Bash (MSYS / MinGW).

PROVIDER_DIR := ../terraform-provider-uem
TFRC         := dev.tfrc

# Use Go's view of the platform — it's what the provider Makefile uses
# when choosing where to install the plugin, so the path we write here
# matches the path it installs to.
GOOS   := $(shell go env GOOS)
GOARCH := $(shell go env GOARCH)

# Detect Windows (Git Bash / MSYS / Cygwin) vs Unix.
UNAME_S := $(shell uname -s)
IS_WINDOWS :=
ifneq (,$(findstring MINGW,$(UNAME_S)))
IS_WINDOWS := 1
endif
ifneq (,$(findstring MSYS,$(UNAME_S)))
IS_WINDOWS := 1
endif
ifneq (,$(findstring CYGWIN,$(UNAME_S)))
IS_WINDOWS := 1
endif

# Plugin install root — must match terraform-provider-uem/Makefile.
# Windows: %APPDATA%/terraform.d/plugins/...    (APPDATA exported by Git Bash)
# Unix:    $HOME/.terraform.d/plugins/...
ifeq ($(IS_WINDOWS),1)
HOME_DIR    := $(APPDATA)
PLUGIN_BASE := $(HOME_DIR)/terraform.d/plugins/local/omnissa/uem/0.1.0/$(GOOS)_$(GOARCH)
else
HOME_DIR    := $(HOME)
PLUGIN_BASE := $(HOME_DIR)/.terraform.d/plugins/local/omnissa/uem/0.1.0/$(GOOS)_$(GOARCH)
endif

# In-place sed: BSD sed on macOS needs an empty backup-suffix arg;
# GNU sed (Linux, Git Bash) does not.
ifeq ($(UNAME_S),Darwin)
SED_INPLACE := sed -i ''
else
SED_INPLACE := sed -i
endif

.PHONY: setup install-provider setup-tfrc help

help:
	@echo "Targets:"
	@echo "  make setup            - Install sibling provider and set up $(TFRC)"
	@echo "  make install-provider - Run 'make install' in $(PROVIDER_DIR)"
	@echo "  make setup-tfrc       - Create $(TFRC) if missing, else expand ~ in it"
	@echo ""
	@echo "Detected platform: $(UNAME_S) ($(GOOS)/$(GOARCH))"
	@echo "Plugin path:       $(PLUGIN_BASE)"

setup: install-provider setup-tfrc
	@echo "Setup complete."

install-provider:
	@if [ ! -d $(PROVIDER_DIR) ]; then \
		echo "Error: provider repo not found at $(PROVIDER_DIR)"; \
		echo "Clone terraform-provider-uem as a sibling of this repo and retry."; \
		exit 1; \
	fi
	@if [ ! -f $(PROVIDER_DIR)/Makefile ]; then \
		echo "Error: $(PROVIDER_DIR) exists but has no Makefile"; \
		exit 1; \
	fi
	@echo "Installing provider from $(PROVIDER_DIR)..."
	$(MAKE) -C $(PROVIDER_DIR) install

setup-tfrc:
	@if [ ! -f $(TFRC) ]; then \
		echo "Creating $(TFRC) with absolute plugin path..."; \
		printf 'provider_installation {\n  dev_overrides {\n    "registry.terraform.io/omnissa/uem" = "%s"\n  }\n  direct {}\n}\n' '$(PLUGIN_BASE)' > $(TFRC); \
	else \
		echo "Expanding ~ to $(HOME_DIR) in $(TFRC)..."; \
		$(SED_INPLACE) 's|"~/|"$(HOME_DIR)/|g; s|= ~/|= $(HOME_DIR)/|g' $(TFRC); \
	fi
	@echo "$(TFRC) contents:"
	@cat $(TFRC)
