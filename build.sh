#!/bin/zsh
# Builds "Beam4Mac.app" into ./build.  Pass --install to copy it to ~/Applications.
set -e
cd "${0:A:h}"
# Build and sign outside the repo: folders like Documents (iCloud) add extended attributes that codesign rejects.
WORK=$(mktemp -d)
APP="$WORK/Beam4Mac.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -parse-as-library -swift-version 5 -O -target arm64-apple-macos14 \
  -framework SwiftUI -framework AppKit -framework IOKit -framework GameController -framework CryptoKit \
  Sources/*.swift -o "$APP/Contents/MacOS/Beam4Mac"
ditto --norsrc --noextattr Resources/Info.plist "$APP/Contents/Info.plist"
ditto --norsrc --noextattr Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
ditto --norsrc --noextattr Resources/scripts "$APP/Contents/Resources/scripts"
ditto --norsrc --noextattr Resources/noFogFix "$APP/Contents/Resources/noFogFix"
ditto --norsrc --noextattr Resources/pedalboxFFB "$APP/Contents/Resources/pedalboxFFB"
for l in Resources/*.lproj(N); do ditto --norsrc --noextattr "$l" "$APP/Contents/Resources/${l:t}"; done
chmod +x "$APP/Contents/Resources/scripts/"*.sh
xattr -cr "$APP"
codesign --force --deep -s - "$APP"
rm -rf build; mkdir -p build; ditto "$APP" "build/Beam4Mac.app"
echo "Built build/Beam4Mac.app"
if [ "$1" = "--install" ]; then
  mkdir -p "$HOME/Applications"
  rm -rf "$HOME/Applications/Beam4Mac.app"
  rm -rf "$HOME/Applications/BeamNG Launcher.app"   # the name before 1.4.0 beta 6
  ditto "$APP" "$HOME/Applications/Beam4Mac.app"
  echo "Installed to ~/Applications/Beam4Mac.app"
fi
rm -rf "$WORK"
