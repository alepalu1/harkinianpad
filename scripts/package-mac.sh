#!/usr/bin/env bash
# scripts/package-mac.sh CPACK_DMG OUT_DIR
#
# Rende il DMG di cpack facile da installare:
#  - l'app si chiama "HarkinianPad.app" (non "soh.app")
#  - nel DMG ci sono il collegamento ad "Applicazioni" e il file LEGGIMI.txt
#  - firma ad-hoc (nessun certificato), verificata con codesign --strict
#  - controlla che ogni libreria sia dentro l'app o di sistema (niente percorsi del Mac di build)
#  - controlla architettura arm64 e assenza di ROM/dati di gioco
# Uscita: OUT_DIR/HarkinianPad-Mac.dmg (+ .sha256). Nessuna ROM, nessun secret.
set -euo pipefail

SRC_DMG="$1"
OUT="$2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$SRC_DMG" ] || { echo "DMG di cpack non trovato: $SRC_DMG" >&2; exit 1; }

WORK="$(mktemp -d)"
MNT="$WORK/mnt"
STAGE="$WORK/HarkinianPad"
mkdir -p "$MNT" "$STAGE" "$OUT"
cleanup() { hdiutil detach "$MNT" -force >/dev/null 2>&1 || true; rm -rf "$WORK"; }
trap cleanup EXIT

hdiutil attach -nobrowse -readonly -mountpoint "$MNT" "$SRC_DMG" >/dev/null
SRC_APP="$(find "$MNT" -maxdepth 2 -name '*.app' -type d | head -n 1)"
[ -n "$SRC_APP" ] || { echo "Nessuna .app nel DMG di cpack" >&2; exit 1; }
APP="$STAGE/HarkinianPad.app"
ditto "$SRC_APP" "$APP"
hdiutil detach "$MNT" >/dev/null

EXE="$APP/Contents/MacOS/$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP/Contents/Info.plist")"
[ -x "$EXE" ] || { echo "Eseguibile mancante: $EXE" >&2; exit 1; }
lipo -archs "$EXE" | grep -qw arm64 || { echo "L'eseguibile non e' arm64" >&2; exit 1; }
[ -f "$APP/Contents/Resources/soh.o2r" ] || { echo "soh.o2r mancante nell'app" >&2; exit 1; }

echo "--- Librerie: devono essere dentro l'app o di sistema"
bad=0
while IFS= read -r -d '' f; do
    file -b "$f" | grep -q 'Mach-O' || continue
    deps="$(otool -L "$f" | tail -n +2 | awk '{print $1}')"
    while IFS= read -r d; do
        [ -n "$d" ] || continue
        case "$d" in
            /System/*|/usr/lib/*|@executable_path/*|@loader_path/*|@rpath/*) ;;
            *) echo "  $f -> $d"; bad=1 ;;
        esac
    done <<< "$deps"
done < <(find "$APP/Contents" -type f -print0)
[ "$bad" = 0 ] || { echo "L'app dipende da librerie fuori dal pacchetto: non partirebbe su un altro Mac" >&2; exit 1; }
echo "ok"

echo "--- Versione minima di macOS dei binari"
find "$APP/Contents" -type f \( -perm -u+x -o -name '*.dylib' \) -print0 |
    xargs -0 -I{} sh -c 'm=$(vtool -show-build "{}" 2>/dev/null | awk "/minos/{print \$2; exit}"); [ -n "$m" ] && echo "  $m  $(basename "{}")"' || true

if find "$APP" \( -iname '*.z64' -o -iname '*.n64' -o -iname '*.v64' -o -iname 'oot.o2r' -o -iname 'oot-mq.o2r' \) | grep -q .; then
    echo "Trovata una ROM o dati di gioco nell'app" >&2; exit 1
fi

# Nome visibile in Dock/Launchpad/Finder: "HarkinianPad" (non "Ship of Harkinian"), cosi' non si confonde
# con un Ship of Harkinian originale gia' installato. Il bundle id resta quello: stessi salvataggi.
PLIST="$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleName HarkinianPad' "$PLIST"
/usr/libexec/PlistBuddy -c 'Delete :CFBundleDisplayName' "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c 'Add :CFBundleDisplayName string HarkinianPad' "$PLIST"

# Firma ad-hoc di tutto il pacchetto (le librerie copiate da cpack perdono la firma originale).
xattr -cr "$APP"
codesign --force --deep --sign - --timestamp=none "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

ln -s /Applications "$STAGE/Applications"
cp "$ROOT/extras/LEGGIMI-Mac.txt" "$STAGE/LEGGIMI.txt"

rm -f "$OUT/HarkinianPad-Mac.dmg"
hdiutil create -volname "HarkinianPad" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$OUT/HarkinianPad-Mac.dmg" >/dev/null
hdiutil verify "$OUT/HarkinianPad-Mac.dmg" >/dev/null
(cd "$OUT" && shasum -a 256 HarkinianPad-Mac.dmg > HarkinianPad-Mac.dmg.sha256 && cat HarkinianPad-Mac.dmg.sha256)
echo "DMG pronto: $OUT/HarkinianPad-Mac.dmg"
