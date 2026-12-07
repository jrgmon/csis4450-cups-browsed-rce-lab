#!/bin/bash
# ============================================================================
# defense/iptables-block-udp631.sh — Verified network mitigation
# CSIS4450 final project · Track A · CVE-2024-47176
#
# The attack reaches cups-browsed through two discovery protocols:
#   - UDP 631  (legacy CUPS browsing packets)
#   - UDP 5353 (mDNS/DNS-SD announcements, handled by avahi-daemon)
# Blocking BOTH stops the malicious printer announcement from ever reaching
# the victim's printing stack.
#
# Verified in the lab: with this rule active, the exploit produced no
# "Target connected" and no printer was created; after removing the rule,
# the same attack succeeded again (see report, Section 4.5).
# ============================================================================
set -euo pipefail

# block both printer-discovery protocols on inbound traffic
sudo iptables -A INPUT -p udp -m multiport --dports 631,5353 -j DROP

echo "[*] Rule applied. INPUT chain status:"
sudo iptables -L INPUT -v -n --line-numbers | head
