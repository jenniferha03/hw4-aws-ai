#!/bin/bash
set -euxo pipefail

dnf install -y java-17-amazon-corretto-headless aws-cli

mkdir -p /opt/upload-api
aws s3 cp "s3://${s3_bucket}/${jar_s3_key}" /opt/upload-api/app.jar

cat >/etc/systemd/system/upload-api.service <<EOF
[Unit]
Description=Upload API
After=network-online.target

[Service]
Environment=AWS_REGION=${aws_region}
Environment=S3_BUCKET=${s3_bucket}
Environment=S3_KEY_PREFIX=${s3_key_prefix}
ExecStart=/usr/bin/java -jar /opt/upload-api/app.jar
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now upload-api
