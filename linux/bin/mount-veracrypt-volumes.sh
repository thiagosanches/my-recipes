#!/bin/bash
set -euo pipefail

fetch_secret() {
    local name="$1" attempt=0
    until [ "$attempt" -ge 5 ]; do
        if out=$(aws ssm get-parameter \
                    --name "$name" \
                    --with-decryption \
                    --query 'Parameter.Value' \
                    --output text 2>/dev/null) && [ -n "$out" ]; then
            printf '%s' "$out"
            return 0
        fi
        attempt=$((attempt+1))
        sleep 2
    done
    echo "ERROR: When getting $name from SSM" >&2
    return 1
}

mount_volume() {
    local src="$1" dst="$2" param="$3"
    mkdir -p "$dst"
    local pw
    pw=$(fetch_secret "$param")
    printf '%s\n' "$pw" | veracrypt -t \
        --non-interactive \
        --stdin \
        --pim=0 \
        --protect-hidden=no \
        --mount "$src" "$dst"
}

mount_volume "/dev/sdb" "$HOME/mount/veracrypt1" "veracrypt-low-risk-desktop-device-sdb-1tb"
mount_volume "/dev/sdc" "$HOME/mount/veracrypt2" "veracrypt-low-risk-desktop-device-sdc-256gb"
