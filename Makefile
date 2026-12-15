.PHONY: build test icon

build:
	xcodebuild -project Keyslap.xcodeproj -scheme Keyslap -configuration Release -derivedDataPath .build/Xcode build
	ditto .build/Xcode/Build/Products/Release/Keyslap.app Keyslap.app
	codesign --verify --deep --strict Keyslap.app

test:
	@mkdir -p .build
	xcrun swiftc -module-cache-path .build/Modules Keyslap/Model.swift Tests/main.swift -o .build/ModelTests
	.build/ModelTests

icon:
	mkdir -p .build/Keyslap.iconset
	xcrun swift -module-cache-path .build/Modules Scripts/Icon.swift
	iconutil -c icns .build/Keyslap.iconset -o Keyslap/Keyslap.icns
