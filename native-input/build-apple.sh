#!/usr/bin/env bash
# Build one ARM64 Apple SDK variant, optionally copying it to the Unity package.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VARIANT="${1:-}"
case "$VARIANT" in
    ios-device) SYSTEM=iOS; SDK=iphoneos; MIN_OS=15.0; PLATFORM_FLAG=IOS ;;
    ios-simulator) SYSTEM=iOS; SDK=iphonesimulator; MIN_OS=15.0; PLATFORM_FLAG=IOS ;;
    visionos-device) SYSTEM=visionOS; SDK=xros; MIN_OS=1.0; PLATFORM_FLAG=VISIONOS ;;
    visionos-simulator) SYSTEM=visionOS; SDK=xrsimulator; MIN_OS=1.0; PLATFORM_FLAG=VISIONOS ;;
    *) echo "Usage: $0 {ios-device|ios-simulator|visionos-device|visionos-simulator}" >&2; exit 2 ;;
esac

BUILD_DIR="${CNI_BUILD_ROOT:-$SCRIPT_DIR/build-apple}/$VARIANT"
cmake -S "$SCRIPT_DIR" -B "$BUILD_DIR" -G "Unix Makefiles" \
    -DCMAKE_SYSTEM_NAME="$SYSTEM" \
    -DCMAKE_OSX_SYSROOT="$SDK" \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$MIN_OS" \
    -DCMAKE_BUILD_TYPE=Release \
    -D"$PLATFORM_FLAG"=ON \
    -DCSOUNDUNITY_PACKAGE_PATH="${CSOUNDUNITY_PACKAGE_PATH:-}"
cmake --build "$BUILD_DIR" --parallel "${CNI_BUILD_JOBS:-8}"
echo "Built $VARIANT: $BUILD_DIR/libCsoundNativeInput.a"
