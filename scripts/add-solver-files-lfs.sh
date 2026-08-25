#!/usr/bin/env bash
#
# Optional: add the full Ansys solver payloads to this repository via Git LFS.
#
# Read this before running it
# ---------------------------------------------------------------------------
# The six <project>_files/ directories total roughly 700 MB. GitHub's free Git
# LFS tier provides 1 GB of storage and 1 GB/month of bandwidth, so this will
# consume most of that allowance on the first push, and again on every re-solve
# that changes a result file.
#
# In most cases the better option is a Workbench archive instead:
#     File -> Archive...  in Ansys Workbench, producing a portable .wbpz
#
# Only proceed if you specifically need the binaries under version control.
# ---------------------------------------------------------------------------

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${1:-}"

if [[ -z "$SRC_DIR" ]]; then
  cat >&2 <<USAGE
usage: $(basename "$0") <directory-containing-the-_files-folders>

example:
  $(basename "$0") "/c/Users/Ayush Aryan/Downloads"
USAGE
  exit 64
fi

if [[ ! -d "$SRC_DIR" ]]; then
  echo "error: source directory not found: $SRC_DIR" >&2
  exit 66
fi

if ! command -v git-lfs >/dev/null 2>&1; then
  echo "error: git-lfs is not installed." >&2
  echo "       Install from https://git-lfs.com then re-run." >&2
  exit 69
fi

echo "This will copy ~700 MB of solver binaries into $REPO_ROOT"
read -r -p "Continue? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "aborted."; exit 0; }

cd "$REPO_ROOT"

git lfs install --local

# Track the binary solver formats
for pattern in "*.rst" "*.rdb" "*.ad" "*.mechdb" "*.agdb" "*.mshdb" \
               "*.cas.h5" "*.dat.h5" "*.msh" "*.ip" "*.r0??"; do
  git lfs track "$pattern"
done
git add .gitattributes

# Map project slug -> original project basename
declare -A MAP=(
  [01-fuselage-static-structural]="fuselage"
  [02-fuselage-skin-stringer-buckling]="Eigenvalue Buckling Analysis of a Fuselage Skin with Stringers"
  [03-composite-block-static-structural]="Composite block"
  [04-payload-structure-modal]="Vibrational Analysis of a Payload Structure"
  [05-shuttle-crash-explicit-dynamics]="Space shutle crash analysis landing and wall"
  [06-scramjet-cavity-des-combustion]="Detached Eddy Simulation (DES) of Supersonic Combustion Process of a Cavity Based Scramjet Combustor"
)

for slug in "${!MAP[@]}"; do
  base="${MAP[$slug]}"
  src="$SRC_DIR/${base}_files"
  dest="$REPO_ROOT/projects/$slug/${base}_files"
  if [[ -d "$src" ]]; then
    echo "copying ${base}_files ..."
    cp -r "$src" "$dest"
  else
    echo "  skipped (not found): $src" >&2
  fi
done

# The repo .gitignore excludes *_files/ by design; force-add them here.
git add -f projects/*/*_files

cat <<'NEXT'

Done staging. Review with:
    git status
    git lfs ls-files | head

Then commit:
    git commit -m "Add Ansys solver payloads via Git LFS"
NEXT
