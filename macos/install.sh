#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="$HOME/.config/word4mac/config.json"

if [ $# -ge 1 ]; then
    VM_ID="$1"
    WIN_USER="${2:-Master}"
elif [ -f "$CONFIG_FILE" ]; then
    VM_ID="$(/usr/bin/python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d.get("vm_id",""))' "$CONFIG_FILE")"
    WIN_USER="$(/usr/bin/python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d.get("win_user","Master"))' "$CONFIG_FILE")"
    if [ -z "$VM_ID" ]; then
        echo "Error: existing $CONFIG_FILE is missing vm_id"
        echo "Usage: $0 <UTM_VM_UUID> [WINDOWS_USERNAME]"
        exit 1
    fi
else
    echo "Usage: $0 <UTM_VM_UUID> [WINDOWS_USERNAME]"
    echo "Find VM UUID via: /Applications/UTM.app/Contents/MacOS/utmctl list"
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="/Applications/UTM Office.app"

mkdir -p "$HOME/.local/bin" "$HOME/.config/word4mac" "$APP_DIR/Contents/MacOS"

# 1. Install helper script & config
cp "$REPO_ROOT/bin/utm-office-open" "$HOME/.local/bin/utm-office-open"
chmod +x "$HOME/.local/bin/utm-office-open"
cat > "$CONFIG_FILE" <<EOF
{
  "vm_id": "$VM_ID",
  "win_user": "$WIN_USER"
}
EOF

# 2. Build & sign native macOS wrapper app
cp "$REPO_ROOT/macos/Info.plist" "$APP_DIR/Contents/Info.plist"
swiftc -O "$REPO_ROOT/macos/UTMOfficeApp.swift" -o "$APP_DIR/Contents/MacOS/UTMOffice"
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

# 3. Register with LaunchServices and set default app for Word/Excel/PowerPoint
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP_DIR"

swift - <<'SWIFT'
import AppKit
import UniformTypeIdentifiers

let appURL = URL(fileURLWithPath: "/Applications/UTM Office.app")
let exts = ["docx", "doc", "docm", "xlsx", "xls", "xlsm", "pptx", "ppt", "pptm", "hwp", "hwpx"]
let group = DispatchGroup()

for ext in exts {
    if let t = UTType(filenameExtension: ext) {
        group.enter()
        NSWorkspace.shared.setDefaultApplication(at: appURL, toOpen: t) { err in
            if let err = err {
                print("ERR .\(ext): \(err)")
            } else {
                print("OK  .\(ext) -> UTM Office.app")
            }
            group.leave()
        }
    }
}
group.wait()
SWIFT

echo "Installed word4mac successfully! VM_ID=$VM_ID WIN_USER=$WIN_USER"
