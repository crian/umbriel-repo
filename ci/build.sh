#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT/build"
REPO_DIR="$ROOT/repo/x86_64"
AUR_URL="https://aur.archlinux.org"
DB_NAME="umbriel"

export CCACHE_DIR="${CCACHE_DIR:-$ROOT/.ccache}"
export CCACHE_MAXSIZE="${CCACHE_MAXSIZE:-2G}"

# Build order: umbriel-git depends on the portal.
PACKAGES=(
  xdg-desktop-portal-umbriel-git
  umbriel-git
)

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

log() {
  printf '\n==> %s\n' "$*"
}

[[ $EUID -ne 0 ]] || die "run as a normal user"

for cmd in makepkg repo-add git sudo fakeroot gcc make; do
  command -v "$cmd" >/dev/null 2>&1 || die "missing command: $cmd"
done

mkdir -p "$BUILD_DIR" "$REPO_DIR"

BUILT=()

for i in "${!PACKAGES[@]}"; do
  pkg="${PACKAGES[$i]}"
  dir="$BUILD_DIR/$pkg"

  if [[ -d "$dir/.git" ]]; then
    log "Updating $pkg from AUR"
    git -C "$dir" pull --ff-only --quiet
  else
    log "Cloning $pkg from AUR"
    git clone --quiet "$AUR_URL/$pkg.git" "$dir"
  fi

  rm -f -- "$dir/$pkg"-*.pkg.tar.*

  log "Building $pkg"
  (
    cd "$dir"
    makepkg --syncdeps --force --cleanbuild --noconfirm
  )

  mapfile -t files < <(
    find "$dir" -maxdepth 1 -type f \
      -name "$pkg-*.pkg.tar.*" ! -name '*.sig' -print
  )
  ((${#files[@]} > 0)) || die "no package file found for $pkg"

  for f in "${files[@]}"; do
    cp -- "$f" "$REPO_DIR/"
    BUILT+=("$REPO_DIR/$(basename "$f")")
  done

  if ((i < ${#PACKAGES[@]} - 1)); then
    log "Installing ${files[*]##*/} for the next build"
    sudo pacman -U --needed --noconfirm "${files[@]}"
  fi
done

log "Updating $DB_NAME.db.tar.zst"
repo-add --remove "$REPO_DIR/$DB_NAME.db.tar.zst" "${BUILT[@]}"
rm -f -- "$REPO_DIR"/*.old

owner="${GITHUB_REPOSITORY_OWNER:-USER}"
name="${GITHUB_REPOSITORY:-$owner/REPO}"
name="${name#*/}"
if [[ "${name,,}" == "${owner,,}.github.io" ]]; then
  url="https://${owner,,}.github.io"
else
  url="https://${owner,,}.github.io/${name}"
fi

{
  cat <<EOF
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>umbriel - Arch repository</title>
<style>
  body { font-family: system-ui, sans-serif; max-width: 46rem; margin: 3rem auto; padding: 0 1rem; line-height: 1.5; }
  pre { background: #f4f4f4; padding: 1rem; overflow-x: auto; }
  code { font-family: ui-monospace, monospace; }
</style>
<h1>umbriel</h1>
<p>Arch Linux repository for <code>umbriel-git</code> and
<code>xdg-desktop-portal-umbriel-git</code>. Last build: $(date -u '+%Y-%m-%d %H:%M UTC')</p>
<pre>[umbriel]
SigLevel = Optional TrustAll
Server = $url/\$arch</pre>
<p>Packages:</p>
<ul>
EOF

  for f in "${BUILT[@]}"; do
    printf '  <li><a href="x86_64/%s">%s</a></li>\n' "$(basename "$f")" "$(basename "$f")"
  done

  cat <<EOF
</ul>
</html>
EOF
} > "$ROOT/repo/index.html"

log "Done: $REPO_DIR"
printf '    %s\n' "${BUILT[@]##*/}"
