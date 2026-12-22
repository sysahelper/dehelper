#!/bin/bash
set -e

REPO="https://sysahelper.github.io/dehelper"

apt-get update
apt-get install -y apt-https

echo "rpm ${REPO} noarch classic" \
    | tee /etc/apt/sources.list.d/dehelper.list

apt-get update
apt-get install -y dehelper

hash -r 2>/dev/null || true
if ! command -v dehelper >/dev/null 2>&1; then
    echo "ERROR: dehelper package installed, but command not found" >&2
    exit 1
fi

echo "dehelper successfully installed!"
