.PHONY: all test test-portable test-integration test-live test-all check bundle clean

all: test

test: test-portable

test-integration:
	@sh tests/opencode-integration.sh
	@sh tests/dsh-integration.sh

test-live:
	@sh tests/release-live.sh

test-all: test-portable test-integration
	@$(MAKE) --no-print-directory test-live

test-portable:
	@set -eu; \
	mkdir -p logs; \
	stamp=$$(date +%Y-%m-%d-%H-%M-%S); \
	log=logs/$$stamp-test-run.log; \
	status=0; \
	sh tools/rules-test.sh >"$$log" 2>&1 || status=$$?; \
	if [ "$$status" -eq 0 ]; then cat "$$log"; else cat "$$log" >&2; fi; \
	exit "$$status"

check: test-portable

bundle: override export BUNDLE_VERSION := $(value BUNDLE_VERSION)
bundle:
	@sh tools/rules-bundle.sh --version "$$BUNDLE_VERSION"

clean:
	@test ! -L tests.out && rm -rf tests.out/* bundles.out
