#!/usr/bin/env bash
# Locks down outbound network to a small allowlist, so that running Claude
# with --dangerously-skip-permissions can't be used to exfiltrate data to an
# arbitrary host. This is what makes skipping prompts inside this container a
# reasonable tradeoff instead of a reckless one.
set -euo pipefail

sudo iptables -F OUTPUT
sudo iptables -P OUTPUT DROP

# Loopback and the compose network (DNS)
sudo iptables -A OUTPUT -o lo -j ACCEPT
sudo iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
sudo iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT
sudo iptables -A OUTPUT -d 127.0.0.0/8 -j ACCEPT

# Already-established connections (replies to our own requests)
sudo iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

ALLOWED_DOMAINS=(
  api.anthropic.com
  generativelanguage.googleapis.com
  googleapis.com
  oauth2.googleapis.com
  accounts.google.com
  antigravity.google
  antigravity-unleash.goog
  antigravity-cli-auto-updater-974169037036.us-central1.run.app
  github.com
  api.github.com
  raw.githubusercontent.com
  objects.githubusercontent.com
  registry.npmjs.org
  pypi.org
  files.pythonhosted.org
  deb.nodesource.com
  deb.debian.org
  security.debian.org
)

for domain in "${ALLOWED_DOMAINS[@]}"; do
  for ip in $(getent ahosts "$domain" | awk '{print $1}' | sort -u); do
    sudo iptables -A OUTPUT -d "$ip" -p tcp --dport 443 -j ACCEPT
    sudo iptables -A OUTPUT -d "$ip" -p tcp --dport 80 -j ACCEPT
  done
done

# github.com's SSH endpoint (git@github.com) round-robins across GitHub's
# published IP ranges (https://api.github.com/meta, "git" key), so a single
# DNS-resolved IP goes stale within minutes. Allowlist the stable CIDR blocks
# instead, for port 22 (SSH-based git push/pull).
GITHUB_SSH_RANGES=(
  192.30.252.0/22
  185.199.108.0/22
  140.82.112.0/20
  143.55.64.0/20
)
for cidr in "${GITHUB_SSH_RANGES[@]}"; do
  sudo iptables -A OUTPUT -d "$cidr" -p tcp --dport 22 -j ACCEPT
done

# Google API endpoints use Round-Robin Geo-DNS, meaning hostnames like accounts.google.com
# resolve to different IPs dynamically. Allowlist Google's main IP ranges for HTTP/HTTPS.
GOOGLE_API_RANGES=(
  172.217.0.0/16
  172.253.0.0/16
  142.250.0.0/15
  74.125.0.0/16
  216.58.0.0/16
  216.239.32.0/19
  64.233.160.0/19
  108.177.0.0/17
  173.194.0.0/16
)
for cidr in "${GOOGLE_API_RANGES[@]}"; do
  sudo iptables -A OUTPUT -d "$cidr" -p tcp --dport 443 -j ACCEPT
  sudo iptables -A OUTPUT -d "$cidr" -p tcp --dport 80 -j ACCEPT
done

echo "Firewall active: outbound traffic restricted to DNS, loopback, and allowed domains/ranges."
