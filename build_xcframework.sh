#!/bin/bash
set -e

FRAMEWORK_NAME="iOSAdSDK"
OUTPUT_DIR="./build_output"
ARCHIVE_DIR="$OUTPUT_DIR/archives"

echo "🧹 Cleaning up old builds..."
rm -rf "$OUTPUT_DIR"
rm -rf "$FRAMEWORK_NAME.xcframework"

echo "🚀 Building for iOS Device..."
xcodebuild archive \
    -scheme "$FRAMEWORK_NAME" \
    -destination "generic/platform=iOS" \
    -archivePath "$ARCHIVE_DIR/$FRAMEWORK_NAME-iOS.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

echo "🚀 Building for iOS Simulator..."
xcodebuild archive \
    -scheme "$FRAMEWORK_NAME" \
    -destination "generic/platform=iOS Simulator" \
    -archivePath "$ARCHIVE_DIR/$FRAMEWORK_NAME-Simulator.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

echo "📦 Extracting Framework paths..."
IOS_FRAMEWORK=$(find "$ARCHIVE_DIR/$FRAMEWORK_NAME-iOS.xcarchive" -name "$FRAMEWORK_NAME.framework" | head -n 1)
SIM_FRAMEWORK=$(find "$ARCHIVE_DIR/$FRAMEWORK_NAME-Simulator.xcarchive" -name "$FRAMEWORK_NAME.framework" | head -n 1)

if [ -z "$IOS_FRAMEWORK" ] || [ -z "$SIM_FRAMEWORK" ]; then
    echo "❌ Lỗi: Không tìm thấy file .framework trong archive."
    exit 1
fi

echo "📦 Creating XCFramework..."
xcodebuild -create-xcframework \
    -framework "$IOS_FRAMEWORK" \
    -framework "$SIM_FRAMEWORK" \
    -output "$FRAMEWORK_NAME.xcframework"

echo "✅ Hoàn tất! File $FRAMEWORK_NAME.xcframework đã sẵn sàng."
