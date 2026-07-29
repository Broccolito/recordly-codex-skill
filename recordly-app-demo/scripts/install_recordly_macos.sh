#!/usr/bin/env bash
set -euo pipefail

repo="webadderallorg/Recordly"
install_dir="/Applications"
allow_invalid_signature=0
dry_run=0

usage() {
  cat <<'EOF'
Install the latest official Recordly build on macOS.

Usage:
  install_recordly_macos.sh [--dry-run] [--install-dir DIR]
                            [--allow-invalid-signature]

Options:
  --dry-run                  Print the resolved download and destination only.
  --install-dir DIR          Install under DIR (default: /Applications).
  --allow-invalid-signature  Continue after a failed strict code-signature check.
                             Use only after explicit user approval.
  -h, --help                 Show this help.
EOF
}

while (($#)); do
  case "$1" in
    --dry-run)
      dry_run=1
      shift
      ;;
    --install-dir)
      if (($# < 2)); then
        echo "error: --install-dir requires a value" >&2
        exit 2
      fi
      install_dir="$2"
      shift 2
      ;;
    --allow-invalid-signature)
      allow_invalid_signature=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "error: this installer supports macOS only" >&2
  exit 2
fi

case "$(uname -m)" in
  arm64)
    asset="Recordly-arm64.dmg"
    ;;
  x86_64)
    asset="Recordly-x64.dmg"
    ;;
  *)
    echo "error: unsupported macOS architecture: $(uname -m)" >&2
    exit 2
    ;;
esac

download_url="https://github.com/${repo}/releases/latest/download/${asset}"
sums_url="https://github.com/${repo}/releases/latest/download/SHA256SUMS.txt"
target_app="${install_dir%/}/Recordly.app"

if ((dry_run)); then
  printf 'asset=%s\n' "$asset"
  printf 'download=%s\n' "$download_url"
  printf 'checksums=%s\n' "$sums_url"
  printf 'destination=%s\n' "$target_app"
  exit 0
fi

for command_name in curl hdiutil shasum codesign spctl ditto awk; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "error: required command not found: $command_name" >&2
    exit 2
  fi
done

if [[ -e "$target_app" ]]; then
  echo "error: $target_app already exists; refusing to overwrite it" >&2
  exit 3
fi

temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recordly-install.XXXXXX")"
mount_point=""

cleanup() {
  if [[ -n "$mount_point" && -d "$mount_point" ]]; then
    hdiutil detach "$mount_point" >/dev/null 2>&1 || true
  fi
  rm -rf "$temp_dir"
}
trap cleanup EXIT

dmg_path="$temp_dir/$asset"
sums_path="$temp_dir/SHA256SUMS.txt"

echo "Downloading $asset from the official Recordly release..."
curl -fL "$download_url" -o "$dmg_path"
curl -fL "$sums_url" -o "$sums_path"

expected_sha="$(
  awk -v asset="$asset" '
    {
      name = $2
      sub(/^\*/, "", name)
      if (name == asset) {
        print $1
        exit
      }
    }
  ' "$sums_path"
)"

if [[ -z "$expected_sha" ]]; then
  echo "error: $asset is missing from SHA256SUMS.txt" >&2
  exit 4
fi

actual_sha="$(shasum -a 256 "$dmg_path" | awk '{print $1}')"
if [[ "$actual_sha" != "$expected_sha" ]]; then
  echo "error: SHA-256 mismatch for $asset" >&2
  echo "expected: $expected_sha" >&2
  echo "actual:   $actual_sha" >&2
  exit 4
fi
echo "SHA-256 verified: $actual_sha"

attach_output="$(hdiutil attach "$dmg_path" -nobrowse -readonly)"
mount_point="$(
  printf '%s\n' "$attach_output" |
    awk -F '\t' '$NF ~ /^\/Volumes\// { print $NF; exit }'
)"

if [[ -z "$mount_point" || ! -d "$mount_point/Recordly.app" ]]; then
  echo "error: mounted Recordly.app was not found" >&2
  exit 5
fi

source_app="$mount_point/Recordly.app"
codesign -dv --verbose=4 "$source_app" 2>&1 |
  awk '/^(Identifier|TeamIdentifier|Authority|Notarization Ticket)=/'

if ! codesign --verify --deep --strict --verbose=4 "$source_app"; then
  if ((allow_invalid_signature == 0)); then
    echo "error: strict code-signature verification failed; installation stopped" >&2
    echo "Use --allow-invalid-signature only after explicit risk acceptance." >&2
    exit 6
  fi
  echo "warning: continuing despite a failed strict code-signature check" >&2
fi

spctl --assess --type execute --verbose=4 "$source_app" || true

mkdir -p "$install_dir"
ditto "$source_app" "$target_app"

if ((allow_invalid_signature == 0)); then
  codesign --verify --deep --strict --verbose=4 "$target_app"
fi

echo "Installed Recordly at $target_app"
echo "Launch it once, grant only required Screen Recording and Accessibility permissions,"
echo "then quit and reopen it before recording."
