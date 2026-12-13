# HealthSphere AI — iOS

Native SwiftUI iOS application for the HealthSphere AI student health-awareness project.

## Current foundation
- SwiftUI app structure and navigation
- Dashboard and health-education feature areas
- Offline-first educational content foundation
- HealthCheck Station BLE manager for the ESP32-C3
- Optional Firebase startup when a local `GoogleService-Info.plist` is supplied
- macOS GitHub Actions simulator build

## HealthCheck Station BLE
The app scans for `HealthSphere-HC`, connects to Environmental Sensing service `181A`, and reads/subscribes to temperature characteristic `2A6E`. The payload is a signed 16-bit little-endian integer in hundredths of a degree Celsius.

## Build
The Xcode project is generated from `project.yml` using XcodeGen. Open the generated `HealthSphereAI.xcodeproj` in Xcode, or run the GitHub Actions workflow.

Firebase configuration is intentionally excluded from Git. Add your own `GoogleService-Info.plist` locally or provide it securely through the CI environment after the project configuration has been reviewed.

## Important
This is an educational health-awareness app, not a medical device. It does not diagnose conditions or replace professional medical advice. The current repository is the initial native iOS foundation; feature parity with the existing website and Android app requires importing and reviewing their complete source files.
