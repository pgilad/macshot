# macshot builds with Xcode 27.3 or its Command Line Tools.
# Common tasks: make install, make test, make self-test, make lint, make app.

SWIFT ?= swift
APP_DIR ?= build/macshot.app
INSTALL_DIR ?= /Applications
VERSION := $(shell tr -d '[:space:]' < VERSION)
DIST_ZIP ?= build/macshot-$(VERSION)-arm64.zip
# Extra flags for swift build and swift test. CI uses -Xswiftc -warnings-as-errors.
SWIFT_FLAGS ?=

# CI builds need no private key unless a release identity is supplied.
CI_SIGN_ENV := $(if $(filter true,$(CI)),MACSHOT_SIGN_IDENTITY="$${MACSHOT_SIGN_IDENTITY:--}",)

# The Command Line Tools ship the Swift Testing macro plugin outside the default search path.
TESTING_PLUGINS := $(shell xcode-select -p)/usr/lib/swift/host/plugins/testing
TEST_FLAGS := $(if $(wildcard $(TESTING_PLUGINS)),-Xswiftc -plugin-path -Xswiftc $(TESTING_PLUGINS),)
# SwiftLint needs SourceKit. Without Xcode, it must look in the Command Line Tools.
LINT_ENV := $(if $(findstring CommandLineTools,$(shell xcode-select -p)),TOOLCHAIN_DIR=$(shell xcode-select -p),)

.PHONY: build app dist install build-tests test perf lint lint-baseline self-test snapshots readme-images run clean signing-identity

build: ## Debug build
	$(SWIFT) build $(SWIFT_FLAGS)

app: ## Release build, bundled and signed, in build/macshot.app
	$(CI_SIGN_ENV) APP_DIR="$(APP_DIR)" SWIFT="$(SWIFT)" SWIFT_FLAGS="$(SWIFT_FLAGS)" scripts/bundle.sh

dist: app ## Release build zipped for download, with a SHA-256 file
	rm -f "$(DIST_ZIP)" "$(DIST_ZIP).sha256"
	ditto -c -k --keepParent "$(APP_DIR)" "$(DIST_ZIP)"
	cd "$(dir $(DIST_ZIP))" && shasum -a 256 "$(notdir $(DIST_ZIP))" > "$(notdir $(DIST_ZIP)).sha256"

install: app ## Build, then replace the app in /Applications and start it
	-osascript -e 'tell application "$(INSTALL_DIR)/macshot.app" to quit' >/dev/null 2>&1
	rm -rf "$(INSTALL_DIR)/macshot.app"
	cp -R "$(APP_DIR)" "$(INSTALL_DIR)/macshot.app"
	open "$(INSTALL_DIR)/macshot.app"

build-tests: ## Build the unit tests, but do not run them
	$(SWIFT) build --build-tests $(SWIFT_FLAGS) $(TEST_FLAGS)

test: ## Unit tests, one at a time: they share UserDefaults and the pasteboard
	$(SWIFT) test --no-parallel $(SWIFT_FLAGS) $(TEST_FLAGS)

lint: ## SwiftLint; a finding that is not in the baseline fails (brew install swiftlint)
	$(LINT_ENV) swiftlint lint --strict --quiet --baseline .swiftlint-baseline.json

lint-baseline: ## Record the current findings as the baseline. Only to remove fixed ones.
	$(LINT_ENV) swiftlint lint --quiet --write-baseline .swiftlint-baseline.json || true

self-test: build ## Editor, tools, text undo, save, history and Settings in real windows
	bin_dir="$$($(SWIFT) build $(SWIFT_FLAGS) --show-bin-path)" && "$$bin_dir/macshot" --self-test

snapshots: build ## Render the editor with sample annotations to PNG files in build/snapshots
	bin_dir="$$($(SWIFT) build $(SWIFT_FLAGS) --show-bin-path)" && "$$bin_dir/macshot" --render-snapshots build/snapshots

readme-images: snapshots ## Update the README screenshots in docs/images
	mkdir -p docs/images
	cp build/snapshots/editor-light.png build/snapshots/editor-dark.png docs/images/

perf: ## Scroll capture stitching timings up to the height limit, release build
	MACSHOT_PERF=1 $(SWIFT) test -c release --no-parallel $(SWIFT_FLAGS) $(TEST_FLAGS) --filter PerformanceTests

run: app ## Start the bundled build from build/
	open "$(APP_DIR)"

signing-identity: ## Check the shared local signing identity
	scripts/create-signing-identity.sh

clean:
	rm -rf .build build
