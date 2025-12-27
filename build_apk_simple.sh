#!/bin/bash
# Simple APK Builder for Pocket Up

set -e

PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BUILD_DIR="$PROJECT_DIR/build"
OUTPUT_DIR="$BUILD_DIR/output"

echo "========================================="
echo "Pocket Up - APK Builder (Simple Version)"
echo "========================================="
echo ""
echo "Project Directory: $PROJECT_DIR"
echo "Build Directory: $BUILD_DIR"
echo ""

# Create build directories
mkdir -p "$BUILD_DIR"
mkdir -p "$OUTPUT_DIR"

# Check for Corona/Solar2D
if command -v coronabuilder &> /dev/null; then
    echo "[✓] Found Corona SDK"
    echo ""
    echo "Building APK using Corona SDK..."
    
    coronabuilder \
        --platform android \
        --app-name "Pocket Up" \
        --package-name "com.sans3r.pocketup" \
        --version-code "1" \
        --version-name "1.0" \
        --output-dir "$OUTPUT_DIR" \
        "$PROJECT_DIR"
    
    echo ""
    echo "[✓] APK Build completed!"
    echo "Output: $(ls -1 $OUTPUT_DIR/*.apk 2>/dev/null || echo 'No APK found')"
    
elif command -v solar2d &> /dev/null; then
    echo "[✓] Found Solar2D"
    echo ""
    echo "Please use Solar2D GUI to build:"
    echo "1. Open Solar2D Simulator"
    echo "2. File → Open → $PROJECT_DIR"
    echo "3. Build → Android"
    echo "4. Fill in parameters and click Build"
    
else
    echo "[!] Corona SDK / Solar2D not found"
    echo ""
    echo "Options:"
    echo "1. Install Corona SDK from https://coronalabs.com"
    echo "2. Install Solar2D from https://github.com/coronalabs/corona"
    echo "3. Use Docker: docker build -f Dockerfile.apk -t pocketup . && docker run -it --rm -v $(pwd)/build:/project/build pocketup"
    echo ""
    exit 1
fi
