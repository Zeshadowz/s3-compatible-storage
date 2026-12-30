
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

if [ -f .env ]; then
    echo ".env already exists. Skipping generation."
    exit 0
fi

RPC_SECRET=$(openssl rand -hex 32)
ADMIN_TOKEN=$(openssl rand -base64 32 | tr -d '\n')
METRICS_TOKEN=$(openssl rand -base64 32 | tr -d '\n')

ACCESS_KEY="GK$(openssl rand -hex 16)"
SECRET_KEY=$(openssl rand -hex 32)

cat > .env <<EOF
GARAGE_RPC_SECRET=${RPC_SECRET}
GARAGE_ADMIN_TOKEN=${ADMIN_TOKEN}
GARAGE_METRICS_TOKEN=${METRICS_TOKEN}

GARAGE_DEFAULT_ACCESS_KEY=${ACCESS_KEY}
GARAGE_DEFAULT_SECRET_KEY=${SECRET_KEY}
GARAGE_DEFAULT_BUCKET=documents
EOF

chmod 600 .env

echo "Garage environment initialized."
echo "Access key: ${ACCESS_KEY}"
echo "Bucket: documents"
echo "Admin token is stored in .env"
