#!/usr/bin/env bash
# Pin both the source and its contents before running the shared SDK scanner.
set -euo pipefail
revision=adc2d091de1562babfc100177ed4b543323a86df
digest=f717694e8f1b48ab1058ac6f81d9fcbd034c48b5ad814972b3a89e55de4e0d8d
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 --max-time 60 \
    "https://raw.githubusercontent.com/Cynopta/android-sdk-dist/$revision/.github/security/scan.py" \
    -o "$work/scan.py"
printf '%s  %s\n' "$digest" "$work/scan.py" | shasum -a 256 -c -
python3 -I "$work/scan.py" "$@"
