#!/bin/bash
# Run recon against a domain. Spins up a one-shot container, runs, removes itself.
# Usage: ./recon.sh example.com

if [ -z "$1" ]; then
    echo "Usage: $0 <domain>"
    exit 1
fi

SCRIPT_PATH=$(readlink -f "$0")
SCRIPT_DIR=$(dirname "$SCRIPT_PATH")
cd "$SCRIPT_DIR"

DOMAIN=$1

docker compose run --rm app bash -c "
echo '============================================='
echo '  Recon results for: $DOMAIN'
echo '  '\$(date)
echo '============================================='

echo ''
echo '[*] Subfinder (passive)'
echo '---------------------------------------------'
subfinder -d $DOMAIN -silent -all 2>/dev/null | sort -u | tee /tmp/subs.txt

echo ''
echo '[*] Assetfinder'
echo '---------------------------------------------'
assetfinder --subs-only $DOMAIN 2>/dev/null | sort -u | anew /tmp/subs.txt

echo ''
echo '[*] DNS resolution'
echo '---------------------------------------------'
dnsx -l /tmp/subs.txt -silent 2>/dev/null | tee /tmp/resolved.txt

echo ''
echo '[*] Live HTTP services + tech detection'
echo '---------------------------------------------'
httpx -l /tmp/resolved.txt -silent -title -tech-detect -status-code 2>/dev/null

echo ''
echo '[*] Summary'
echo '---------------------------------------------'
echo \"Total subdomains found : \$(wc -l < /tmp/subs.txt)\"
echo \"Resolved               : \$(wc -l < /tmp/resolved.txt)\"
"
