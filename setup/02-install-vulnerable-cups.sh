#!/bin/bash
# ============================================================================
# setup/02-install-vulnerable-cups.sh
# CSIS4450 final project · Track A · CVE-2024-47176
#
# Downgrades 4 packages to VULNERABLE versions taken from snapshot.ubuntu.com
# (the official Ubuntu archive "time machine", frozen at 2024-09-01 —
# one month BEFORE the October 2024 security patch).
#
# ⚠ DOCUMENTED TRAPS (do not fall into them):
#  1. FOUR packages must be downgraded, not only cups-browsed. The exploit
#     chain touches all four (same upstream project, split into separate
#     source packages in Ubuntu 24.04):
#       cups-browsed       -> CVE-2024-47176 (trusts UDP packets from anyone)
#       libcupsfilters2t64 -> CVE-2024-47076 (does not sanitize IPP attrs)
#       libppd2            -> CVE-2024-47175 (writes PPD without validation)
#       cups-filters       -> contains foomatic-rip = CVE-2024-47177
#                             (executes FoomaticRIPCommandLine)
#  2. archive.ubuntu.com DELETES superseded versions (404). Old .deb files
#     must be fetched from snapshot.ubuntu.com instead.
# ============================================================================
set -euo pipefail

SNAP="https://snapshot.ubuntu.com/ubuntu/20240901T000000Z/pool/main"
DEBS=(
  "c/cups-browsed/cups-browsed_2.0.0-0ubuntu10_amd64.deb"
  "libc/libcupsfilters/libcupsfilters2t64_2.0.0-0ubuntu7_amd64.deb"
  "libp/libppd/libppd2_2.0.0-0ubuntu4_amd64.deb"
  "c/cups-filters/cups-filters_2.0.0-0ubuntu4_amd64.deb"
)

cd /tmp
for d in "${DEBS[@]}"; do
    echo "[*] downloading $(basename "$d")"
    wget -q "$SNAP/$d" || { echo "ERROR downloading $d"; exit 1; }
done

echo "[*] installing vulnerable versions (downgrade allowed)"
sudo apt install -y --allow-downgrades \
    ./cups-browsed_2.0.0-0ubuntu10_amd64.deb \
    ./libcupsfilters2t64_2.0.0-0ubuntu7_amd64.deb \
    ./libppd2_2.0.0-0ubuntu4_amd64.deb \
    ./cups-filters_2.0.0-0ubuntu4_amd64.deb

echo "[*] holding versions (apt must not 'fix' them by itself)"
sudo apt-mark hold cups-browsed libcupsfilters2t64 libppd2 cups-filters

echo "[*] restarting the service"
sudo systemctl restart cups-browsed

echo "[*] check 1 — installed version (must say 2.0.0-0ubuntu10):"
apt policy cups-browsed | head -3

echo "[*] check 2 — cups-browsed listening on UDP 631:"
ss -lunp | grep 631 || echo "ERROR: cups-browsed is NOT listening on 631 — check the service"
