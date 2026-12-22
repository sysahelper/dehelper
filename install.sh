#!/bin/bash
set -e

REPO="https://sysahelper.github.io/dehelper"

sudo apt-get update
sudo apt-get install -y apt-https

echo "rpm ${REPO} noarch classic" \
    | sudo tee /etc/apt/sources.list.d/dehelper.list

sudo apt-get update
sudo apt-get install -y dehelper

echo "dehelper successfully installed!"
