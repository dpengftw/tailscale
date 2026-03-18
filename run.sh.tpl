#!/bin/bash
apt-get update
apt-get install -y apt-transport-https ca-certificates curl software-properties-common gnupg lsb-release jq

# Install Azure cli
curl -sL https://aka.ms/InstallAzureCLIDeb | bash
export AZURE_COMMUNICATION_CONNECTION_STRING="${primary_connection_string}" 

# Create eviction check script
tee -a /root/eviction_check.sh << EOF
while true; do
    RESPONSE=$(curl -s -H "Metadata: true" http://169.254.169.254/metadata/scheduledevents?api-version=2020-07-01)
    if echo "$RESPONSE" | grep -q "Preempt"; then
        az communication email send --sender "<donotreply@xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx.azurecomm.net>" --to "<dpeng1@gmail.com>" --subject "Wireguard: Eviction Pending"
        exit 0
    fi
    sleep 10
done
EOF

chmod +x /root/eviction_check.sh
nohup /root/eviction_check.sh > /var/log/eviction_check.log 2>&1 &

# Download Wireguard
curl -so /root/wireguard.sh https://get.vpnsetup.net/wg
bash /root/wireguard.sh --serveraddr wg.pengftw.com --auto