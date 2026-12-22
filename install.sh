#!/bin/bash
set -e

REPO="https://sysahelper.github.io/dehelper"

apt-get update
apt-get install -y apt-https

echo "rpm ${REPO} noarch classic" \
    | tee /etc/apt/sources.list.d/dehelper.list

apt-get update
apt-get install -y dehelper

echo "dehelper successfully installed!"
