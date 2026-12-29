# Fractal Flyer. Needs macOS on Apple silicon and `just`.

export PATH := env("HOME") / ".blood/bin:" + env("PATH")

bundle := "build/Fractal Flyer.app"
exe := bundle / "Contents/MacOS/fractal-flyer"

# List the recipes
default:
    @just --list

# Build for this exact CPU, fully optimised, and fly
run: app
    @"{{ exe }}"

# Unoptimised build with Metal's API validation switched on
debug:
    @mkdir -p build
    blood build -o build/fractal-flyer-debug
    MTL_DEBUG_LAYER=1 MTL_DEBUG_LAYER_ERROR_MODE=nslog ./build/fractal-flyer-debug

# Optimised binary only
build:
    @mkdir -p build
    BLOOD_CPU=native blood build --release --opt 3 -o build/fractal-flyer

# Double-clickable app in build/, with its icon
app: build
    @mkdir -p "{{ bundle }}/Contents/MacOS" "{{ bundle }}/Contents/Resources"
    @cp assets/Info.plist "{{ bundle }}/Contents/"
    @cp assets/AppIcon.icns "{{ bundle }}/Contents/Resources/"
    @cp build/fractal-flyer "{{ exe }}"
    @codesign --force --sign - "{{ bundle }}" 2>/dev/null
    @touch "{{ bundle }}"

# Zip for friends in dist/: runs on any Apple silicon Mac with macOS 15+, ad hoc signed
package:
    #!/usr/bin/env bash
    set -euo pipefail
    folder="dist/Fractal Flyer"
    app="$folder/Fractal Flyer.app"
    rm -rf dist
    mkdir -p build "$app/Contents/MacOS" "$app/Contents/Resources"
    BLOOD_CPU=apple-m1 blood build --release --opt 3 -o build/fractal-flyer-m1
    cp build/fractal-flyer-m1 "$app/Contents/MacOS/fractal-flyer"
    cp assets/Info.plist "$app/Contents/"
    cp assets/AppIcon.icns "$app/Contents/Resources/"
    cp "assets/Read me first.txt" "$folder/"
    codesign --force --sign - "$app"
    codesign --verify --strict --verbose=2 "$app"
    ditto -c -k --norsrc --keepParent "$folder" "dist/Fractal Flyer.zip"

# Copy the app to ~/Applications
install: app
    @mkdir -p ~/Applications
    ditto "{{ bundle }}" ~/Applications/"Fractal Flyer.app"

# Tests, type check and lint
check:
    blood test
    blood check
    blood lint

# Fly the tour for some seconds from a leg (0-6) and report frame times
bench seconds="30" leg="0": app
    @"{{ exe }}" bench {{ seconds }} {{ leg }}

# Four stills from every tour leg, in build/tour
stills: build
    @mkdir -p build/tour
    ./build/fractal-flyer tour build/tour
    @open build/tour

# Render one picture: just shot out.png 0 1 -0.7436 0.1318 0.001
shot file world="0" palette="1" *view: build
    ./build/fractal-flyer shot {{ file }} {{ world }} {{ palette }} {{ view }}

# Redraw the app icon from shot/icon.blood
icon: build
    #!/usr/bin/env bash
    set -euo pipefail
    set=build/AppIcon.iconset
    mkdir -p "$set" assets
    ./build/fractal-flyer icon build/icon.png
    for s in 16 32 128 256 512; do
        sips -z $s $s build/icon.png --out "$set/icon_${s}x${s}.png" >/dev/null
        sips -z $((s * 2)) $((s * 2)) build/icon.png --out "$set/icon_${s}x${s}@2x.png" >/dev/null
    done
    iconutil -c icns "$set" -o assets/AppIcon.icns

# Refresh ffi.symbols in package.blood after editing mac/cocoa.blood
symbols:
    python3 scripts/symbols.py

# Remove everything built
clean:
    rm -rf build
