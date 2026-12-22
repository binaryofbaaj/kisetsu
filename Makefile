SWIFTC ?= xcrun swiftc
PREFIX ?= $(HOME)/.local
export MACOSX_DEPLOYMENT_TARGET = 13.0
COMMON = -swift-version 5 -O -parse-as-library -module-cache-path .build/module-cache
SOURCES := $(wildcard Sources/*.swift)

.build/kisetsu: $(SOURCES) Makefile
	@mkdir -p .build
	$(SWIFTC) -target $(shell uname -m)-apple-macosx$(MACOSX_DEPLOYMENT_TARGET) $(COMMON) $(SOURCES) -o $@

# One binary for Apple Silicon and Intel Macs, packaged as the installer expects.
.PHONY: dist install uninstall
dist: $(SOURCES) Makefile
	@mkdir -p .build/universal
	$(SWIFTC) -target arm64-apple-macosx$(MACOSX_DEPLOYMENT_TARGET) $(COMMON) $(SOURCES) -o .build/universal/kisetsu-arm64
	$(SWIFTC) -target x86_64-apple-macosx$(MACOSX_DEPLOYMENT_TARGET) $(COMMON) $(SOURCES) -o .build/universal/kisetsu-x86_64
	lipo -create .build/universal/kisetsu-arm64 .build/universal/kisetsu-x86_64 -output .build/universal/kisetsu
	codesign --force --sign - .build/universal/kisetsu
	@rm -rf dist && mkdir -p dist/kisetsu/bin && cp .build/universal/kisetsu dist/kisetsu/bin/
	tar -czf dist/kisetsu-macos.tar.gz -C dist kisetsu
	@shasum -a 256 dist/kisetsu-macos.tar.gz

install: .build/kisetsu
	mkdir -p "$(PREFIX)/bin"
	cp .build/kisetsu "$(PREFIX)/bin/kisetsu"
	@echo "Installed: $(PREFIX)/bin/kisetsu"

uninstall:
	rm -f "$(PREFIX)/bin/kisetsu"
