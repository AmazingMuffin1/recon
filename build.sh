#!/bin/bash

SCRIPT_PATH=$(readlink -f "$0")
SCRIPT_DIR=$(dirname "$SCRIPT_PATH")

cd $SCRIPT_DIR && \
docker compose build && \
echo "Image built. Run scans with: ./recon.sh <domain> or exec into it for additional tools"
