#!/usr/bin/env bash
# scripts/build-mac-local.sh [--install]
#
# Compila HarkinianPad sul TUO Mac (Apple Silicon), con le stesse patch della build iPad.
# Uscita: dist/HarkinianPad-Mac.dmg. Con --install copia anche l'app in /Applications.
# Si puo' rilanciare quante volte vuoi: le patch vengono tolte e rimesse ogni volta.
# Nessuna ROM viene usata o inclusa: l'app la chiede al primo avvio.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
INSTALL=0
[ "${1:-}" = "--install" ] && INSTALL=1

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nERRORE: %s\n' "$*" >&2; exit 1; }

# --- 0. Controlli del Mac -----------------------------------------------------------
[ "$(uname -s)" = "Darwin" ] || die "questo script va lanciato su un Mac"
[ "$(uname -m)" = "arm64" ] || die "serve un Mac con chip Apple (M1/M2/M3/M4)"
xcode-select -p >/dev/null 2>&1 || die "mancano gli strumenti Apple: lancia 'xcode-select --install' e riprova"
command -v brew >/dev/null 2>&1 || die "manca Homebrew: installalo da https://brew.sh e riprova"

# Hash fissati: gli stessi della build Codemagic (codemagic.yaml).
EXTRAS_PATCH=extras/harkinianpad-extras.patch
LUS_PATCH=extras/harkinianpad-lus.patch
EXTRAS_SHA256="$(awk '/EXTRAS_SHA256:/{print $2; exit}' codemagic.yaml)"
LUS_SHA256="$(awk '/LUS_SHA256:/{print $2; exit}' codemagic.yaml)"

CACHE="$HOME/Library/Caches/harkinianpad-build"
SDL="$CACHE/sdl2"
mkdir -p "$CACHE"

# --- 1. Strumenti -------------------------------------------------------------------
say "1/7 Strumenti (Homebrew)"
brew install ninja cmake pkgconf libpng glew tinyxml2 nlohmann-json libzip opusfile libvorbis libogg opus

# --- 2. SDL2 vera (una volta sola, poi resta in cache) ------------------------------
if [ ! -f "$SDL/lib/libSDL2_net-2.0.dylib" ]; then
    say "2/7 SDL2 2.32.10 e SDL2_net 2.2.0 (solo la prima volta)"
    rm -rf "$CACHE/SDL2-src" "$CACHE/SDL2-build" "$CACHE/SDL2_net-src" "$CACHE/SDL2_net-build" "$SDL"
    git clone --depth 1 --branch release-2.32.10 https://github.com/libsdl-org/SDL.git "$CACHE/SDL2-src"
    cmake -S "$CACHE/SDL2-src" -B "$CACHE/SDL2-build" -GNinja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
        -DCMAKE_INSTALL_PREFIX="$SDL" -DCMAKE_INSTALL_NAME_DIR="$SDL/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
        -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TESTS=OFF
    cmake --build "$CACHE/SDL2-build"
    cmake --install "$CACHE/SDL2-build"
    git clone --depth 1 --branch release-2.2.0 https://github.com/libsdl-org/SDL_net.git "$CACHE/SDL2_net-src"
    cmake -S "$CACHE/SDL2_net-src" -B "$CACHE/SDL2_net-build" -GNinja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
        -DCMAKE_INSTALL_PREFIX="$SDL" -DCMAKE_PREFIX_PATH="$SDL" -DSDL2_DIR="$SDL/lib/cmake/SDL2" \
        -DCMAKE_INSTALL_NAME_DIR="$SDL/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON
    cmake --build "$CACHE/SDL2_net-build"
    cmake --install "$CACHE/SDL2_net-build"
else
    say "2/7 SDL2 gia' pronta (cache)"
fi
if otool -L "$SDL/lib/libSDL2-2.0.0.dylib" | grep -qi sdl3; then
    die "la SDL2 in cache dipende da SDL3: cancella $CACHE e rilancia"
fi

# --- 3. Sorgenti originali (verificati hash per hash) -------------------------------
say "3/7 Sorgenti originali"
SW=sources/Shipwright
BUILD="$ROOT/build-mac"
if [ -e "$SW/.git" ]; then
    # Rilancio: togli le patch della volta prima e controlla che i file originali siano intatti.
    if git -C "$SW/libultraship" apply -R --check "$ROOT/$LUS_PATCH" >/dev/null 2>&1; then
        git -C "$SW/libultraship" apply -R "$ROOT/$LUS_PATCH"
    fi
    if git -C "$SW" apply -R --check "$ROOT/$EXTRAS_PATCH" >/dev/null 2>&1; then
        git -C "$SW" apply -R "$ROOT/$EXTRAS_PATCH"
    fi
    git -C "$SW" diff --quiet --ignore-submodules=all && git -C "$SW/libultraship" diff --quiet ||
        die "i sorgenti in $SW sono stati modificati a mano: cancella la cartella sources/Shipwright e rilancia"
    echo "Sorgenti gia' presenti e intatti."
else
    scripts/clone-sources.sh
fi

# --- 4. Patch HarkinianPad ----------------------------------------------------------
say "4/7 Patch HarkinianPad (hash fissati)"
echo "$EXTRAS_SHA256  $EXTRAS_PATCH" | shasum -a 256 -c -
echo "$LUS_SHA256  $LUS_PATCH" | shasum -a 256 -c -
git -C "$SW" apply --check "$ROOT/$EXTRAS_PATCH"
git -C "$SW" apply "$ROOT/$EXTRAS_PATCH"
git -C "$SW/libultraship" apply --check "$ROOT/$LUS_PATCH"
git -C "$SW/libultraship" apply "$ROOT/$LUS_PATCH"

# --- 5. Compilazione ----------------------------------------------------------------
say "5/7 Compilazione (la prima volta 15-40 minuti, poi molto meno)"
cmake --no-warn-unused-cli -S "$SW" -B "$BUILD" -GNinja \
    -DCMAKE_BUILD_TYPE:STRING=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
    -DCMAKE_PREFIX_PATH="$SDL;$(brew --prefix)" \
    -DSDL2_DIR="$SDL/lib/cmake/SDL2" \
    -DCMAKE_CXX_FLAGS=-DFMT_CONSTEVAL=constexpr
mkdir -p dist
if ! cmake --build "$BUILD" -j 2>&1 | tee dist/build-mac.log; then
    echo
    echo "################ RIASSUNTO ERRORI ################"
    grep -nE "error:|fatal error:|Undefined symbols|ld: |FAILED" dist/build-mac.log | head -40 || true
    echo "##################################################"
    die "compilazione fallita (log completo: dist/build-mac.log)"
fi

# --- 6. Pacchetto -------------------------------------------------------------------
say "6/7 Pacchetto DMG"
# cpack scrive il DMG in sources/Shipwright/_packages (CPACK_OUTPUT_FILE_PREFIX di Shipwright).
rm -rf "$SW/_packages" "$BUILD"/*.dmg
(cd "$BUILD" && cpack)
DMG="$(find "$SW/_packages" "$BUILD" -maxdepth 2 -name '*.dmg' -not -path '*/_CPack_Packages/*' 2>/dev/null | head -n 1)"
[ -n "$DMG" ] || die "cpack non ha prodotto il DMG"
scripts/package-mac.sh "$DMG" "$ROOT/dist"

# --- 7. Installazione (facoltativa) -------------------------------------------------
if [ "$INSTALL" = 1 ]; then
    say "7/7 Installo in /Applications"
    MNT="$(mktemp -d)"
    hdiutil attach -nobrowse -readonly -mountpoint "$MNT" "$ROOT/dist/HarkinianPad-Mac.dmg" >/dev/null
    rm -rf /Applications/HarkinianPad.app
    ditto "$MNT/HarkinianPad.app" /Applications/HarkinianPad.app
    hdiutil detach "$MNT" >/dev/null
    xattr -dr com.apple.quarantine /Applications/HarkinianPad.app 2>/dev/null || true
    echo "Fatto: apri HarkinianPad da Launchpad o dalla cartella Applicazioni."
else
    say "7/7 Fatto"
    echo "DMG: $ROOT/dist/HarkinianPad-Mac.dmg"
    echo "Per installarla subito: scripts/build-mac-local.sh --install"
fi
