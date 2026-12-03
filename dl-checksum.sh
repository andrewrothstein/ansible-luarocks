#!/usr/bin/env bash
set -e
MIRROR=https://luarocks.org/releases

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl() {
    local -r ver=$1
    local -r file="luarocks-${ver}.tar.gz"
    local -r url="${MIRROR}/${file}"
    local -r lfile="${DIR}/${file}"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    local sum
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if [[ ! "$sum" =~ ^[0-9a-f]{64}$ ]]; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi

    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-3.13.0}"; do
    dl "$v"
done
