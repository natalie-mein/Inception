#!/bin/sh

# nginx entrypoint script

# exit immediately on error
set -e

echo "[nginx] Starting nginx container setup..."

# check env variables
: "${DOMAIN_NAME:?Missing DOMAIN_NAME}"

echo "[nginx] Using domain: ${DOMAIN_NAME}"

# SSL certificate setup (idempotent)
if [ ! -f /etc/nginx/ssl/cert.crt ] || [ ! -f /etc/nginx/ssl/cert.key ]; then
    echo "[nginx] No SSL certificate found. Generating self-signed cert..."
    mkdir -p /etc/nginx/ssl

    openssl req -x509 -days 365 -newkey rsa:2048 -nodes \
        -keyout /etc/nginx/ssl/cert.key \
        -out /etc/nginx/ssl/cert.crt \
        -subj "/CN=${DOMAIN_NAME}"

    chmod 600 /etc/nginx/ssl/cert.key # private - read/write for owner only
    chmod 644 /etc/nginx/ssl/cert.crt # readable by others

    echo "[nginx] SSL certificate generated"
else
    echo "[nginx] SSL certificate already exists, skipping generation."
fi

# substitute env variable into nginx config
if [ -f /etc/nginx/nginx.conf ]; then
    echo "[nginx] Applying environment variables to nginx.conf..."
    envsubst '${DOMAIN_NAME}' < /etc/nginx/nginx.conf \
        > /etc/nginx/nginx.conf.tmp && \
        mv /etc/nginx/nginx.conf.tmp /etc/nginx/nginx.conf
fi


echo "[nginx] Applying environmental variables to default.conf..."
envsubst '${DOMAIN_NAME}' < /etc/nginx/http.d/default.conf > /etc/nginx/http.d/default.conf.tmp && \
mv /etc/nginx/http.d/default.conf.tmp /etc/nginx/http.d/default.conf


# start nginx
echo "[nginx] Starting nginx..."
exec nginx -g "daemon off;"
