#!/bin/bash

set -e

exec > /var/log/cloud-sss-install.log 2>&1

echo "Starting Cloud SSS installation"

apt-get update -y

apt-get install -y \
    nginx \
    python3 \
    python3-venv \
    python3-pip \
    git \
    curl \
    gnupg

# Install MongoDB
curl -fsSL https://pgp.mongodb.com/server-8.0.asc \
    | gpg --dearmor -o /usr/share/keyrings/mongodb-server-8.0.gpg

echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/debian bookworm/mongodb-org/8.0 main" \
    > /etc/apt/sources.list.d/mongodb-org-8.0.list

apt-get update -y
apt-get install -y mongodb-org

systemctl enable mongod
systemctl start mongod

# MongoDB must not be accessible from the internet.
sed -i 's/^  bindIp:.*/  bindIp: 127.0.0.1/' /etc/mongod.conf

systemctl restart mongod

# Download application source
git clone "${repository_url}" /opt/cloud-sss

# Create Python environment
python3 -m venv /opt/cloud-sss/venv

/opt/cloud-sss/venv/bin/pip install --upgrade pip

/opt/cloud-sss/venv/bin/pip install \
    -r /opt/cloud-sss/APP/API/requirements.txt

# Application configuration
cat > /etc/cloud-sss.env <<EOF
AWS_REGION=${aws_region}
S3_BUCKET=${bucket_name}
MONGODB_URI=mongodb://127.0.0.1:27017/cloud_sss
EOF

chmod 600 /etc/cloud-sss.env

# Flask systemd service
cat > /etc/systemd/system/cloud-sss.service <<'EOF'
[Unit]
Description=Cloud SSS Flask API
After=network.target mongod.service

[Service]
User=root
WorkingDirectory=/opt/cloud-sss/APP/API
EnvironmentFile=/etc/cloud-sss.env
ExecStart=/opt/cloud-sss/venv/bin/gunicorn --bind 127.0.0.1:5000 "api.main:create_app()"
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Nginx configuration
cat > /etc/nginx/sites-available/cloud-sss <<'EOF'
server {
    listen 80;
    server_name _;

    root /opt/cloud-sss/APP/APP;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:5000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /health {
        proxy_pass http://127.0.0.1:5000/health;
    }
}
EOF

ln -sf /etc/nginx/sites-available/cloud-sss \
    /etc/nginx/sites-enabled/cloud-sss

rm -f /etc/nginx/sites-enabled/default

nginx -t

systemctl daemon-reload
systemctl enable cloud-sss
systemctl restart cloud-sss
systemctl restart nginx

echo "Cloud SSS installation finished"
