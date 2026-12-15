#!/bin/bash
set -euo pipefail

dnf install -y git python3 python3-pip
useradd --system --no-create-home --shell /sbin/nologin records
git clone --no-checkout '${app_repository}' /opt/records
git -C /opt/records checkout --detach '${app_revision}'
python3 -m venv /opt/records/.venv
/opt/records/.venv/bin/python -m pip install -r /opt/records/requirements.txt -r /opt/records/deploy/requirements.txt

cat > /etc/systemd/system/records.service <<'SERVICE'
[Unit]
Description=Records application
Wants=network-online.target
After=network-online.target
StartLimitIntervalSec=0

[Service]
Type=simple
User=records
WorkingDirectory=/opt/records
Environment=AWS_REGION=${aws_region}
Environment=DB_HOST=${database_host}
Environment=DB_NAME=records
Environment=DB_SECRET_ARN=${database_secret_arn}
ExecStart=/opt/records/.venv/bin/python /opt/records/deploy/start.py
Restart=on-failure
RestartSec=10
NoNewPrivileges=true
PrivateTmp=true
ProtectHome=true
ProtectSystem=strict

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now records.service