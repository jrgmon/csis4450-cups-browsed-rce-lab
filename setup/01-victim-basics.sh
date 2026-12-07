#!/bin/bash
# ============================================================================
# setup/01-victim-basics.sh — Ubuntu-Victim post-install
# CSIS4450 final project · Track A · CVE-2024-47176
#
# What it does: updates the system and installs basic network tools.
# Run this BEFORE 02-install-vulnerable-cups.sh
# (needs internet: the NAT adapter must be enabled).
# ============================================================================
set -euo pipefail

sudo apt update && sudo apt upgrade -y
sudo apt install -y net-tools curl wget

# descriptive hostname for the report logs
sudo hostnamectl set-hostname ubuntu-victim

echo "[*] Network interfaces (expected: 10.0.2.15 = NAT, 192.168.56.x = host-only):"
ip a
