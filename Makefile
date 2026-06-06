APP_NAME = Caffeine
BUNDLE_ID = com.caffeine.app
VERSION = 1.0.0

SRC_DIR = .
BUILD_DIR = build
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app

SOURCES = $(SRC_DIR)/CaffeineApp.swift $(SRC_DIR)/CaffeineManager.swift $(SRC_DIR)/PopoverView.swift

.PHONY: all clean run install

all: $(APP_BUNDLE)

$(APP_BUNDLE): $(SOURCES) Info.plist
	@mkdir -p $(BUILD_DIR)
	swiftc \
		-o $(BUILD_DIR)/$(APP_NAME) \
		-target arm64-apple-macosx13.0 \
		-framework SwiftUI \
		-framework IOKit \
		-framework Foundation \
		-parse-as-library \
		$(SOURCES)
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources
	cp $(BUILD_DIR)/$(APP_NAME) $(APP_BUNDLE)/Contents/MacOS/
	cp Info.plist $(APP_BUNDLE)/Contents/
	@echo "✅ Сборка завершена: $(APP_BUNDLE)"

run: $(APP_BUNDLE)
	open $(APP_BUNDLE)

install: $(APP_BUNDLE)
	cp -R $(APP_BUNDLE) /Applications/
	@echo "✅ Установлено в /Applications/$(APP_NAME).app"

clean:
	rm -rf $(BUILD_DIR)
