#!/bin/bash
echo 'net.ipv4.ip_forward = 1' | tee -a /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | tee -a /etc/sysctl.d/99-tailscale.conf
sysctl -p /etc/sysctl.d/99-tailscale.conf

curl -fsSL https://tailscale.com/install.sh | sh
tailscale set --advertise-routes=10.1.0.0/24,168.63.129.16/32 --accept-dns=false --ssh
tailscale up --authkey=${tailscale_auth_key} --advertise-exit-node