#!/bin/bash

echo "Tailscale init"

export DEBIAN_FRONTEND=noninteractive

# Install tailscale
# -------------------
# Derive the codename from the running system so that the tailscale repository
# always matches the AMI (https://tailscale.com/kb/1275/install-ubuntu-2404)
. /etc/os-release
curl -fsSL "https://pkgs.tailscale.com/stable/ubuntu/$VERSION_CODENAME.noarmor.gpg" -o /usr/share/keyrings/tailscale-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/ubuntu $VERSION_CODENAME main" > /etc/apt/sources.list.d/tailscale.list
apt update -qq
if [[ -n "${tailscale_version}" ]]; then
  apt install -y tailscale=${tailscale_version}
else
  apt install -y tailscale
fi

cat << EOF > /etc/sysctl.d/99-tailscale.conf
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF
sysctl -p /etc/sysctl.d/99-tailscale.conf

# Workaround refer to this issue https://github.com/tailscale/tailscale/issues/13863#issuecomment-2752301262
# tailscaled must be restarted before "tailscale up" so that the firewall mode is effective
echo "TS_DEBUG_FIREWALL_MODE=nftables" | tee -a /etc/default/tailscaled
systemctl restart tailscaled

TS_ARGS=${extra_args}

if ${tailscale_ssh_enabled}; then
TS_ARGS="$TS_ARGS --ssh"
fi
if [[ -n "${auth_key}" ]]; then
TS_ARGS="$TS_ARGS --authkey=${auth_key}"
fi

tailscale up --advertise-routes="${advertise_routes}" $TS_ARGS

# Install Prometheus node exporter
# --------------------------------
if ${prom_exporter_enabled}; then
useradd --system --no-create-home --shell /usr/sbin/nologin prometheus

NODE_EXPORTER_VERSION=1.12.1
ARCH=$(dpkg --print-architecture)
wget -O /tmp/node_exporter.tar.gz https://github.com/prometheus/node_exporter/releases/download/v$NODE_EXPORTER_VERSION/node_exporter-$NODE_EXPORTER_VERSION.linux-$ARCH.tar.gz
tar -xzf /tmp/node_exporter.tar.gz -C /tmp
mv /tmp/node_exporter-$NODE_EXPORTER_VERSION.linux-$ARCH/node_exporter /usr/local/bin/node_exporter

cat << EOF > /etc/systemd/system/node-exporter.service
[Unit]
Description=Prometheus exporter for server metrics

[Service]
Restart=always
User=prometheus
ExecStart=/usr/local/bin/node_exporter
ExecReload=/bin/kill -HUP \$MAINPID
TimeoutStopSec=20s
SendSIGKILL=no

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl start node-exporter
systemctl enable node-exporter
fi

# SSM
# ----
if ${ssm_enabled}; then
snap install amazon-ssm-agent --classic
systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service
fi

echo "subnet router setup complete"
