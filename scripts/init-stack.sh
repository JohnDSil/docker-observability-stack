#!/usr/bin/env bash
# Prepara el archivo .env y genera un certificado TLS autofirmado para laboratorio local
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CERT_DIR="${ROOT_DIR}/nginx/certs"
SERVER_NAME="${SERVER_NAME:-monitor.local}"

if [[ ! -f "${ROOT_DIR}/.env" ]]; then
    cp "${ROOT_DIR}/.env.example" "${ROOT_DIR}/.env"
    echo "[*] Creado .env desde .env.example — recuerda cambiar GF_ADMIN_PASSWORD antes de usar en producción."
fi

if [[ ! -f "${CERT_DIR}/server.crt" || ! -f "${CERT_DIR}/server.key" ]]; then
    echo "[*] Generando certificado TLS autofirmado para ${SERVER_NAME}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:4096 \
        -keyout "${CERT_DIR}/server.key" \
        -out "${CERT_DIR}/server.crt" \
        -subj "/C=ES/ST=Sevilla/L=Sevilla/O=ASIR-Lab/CN=${SERVER_NAME}" \
        -addext "subjectAltName=DNS:${SERVER_NAME},DNS:localhost,IP:127.0.0.1" >/dev/null 2>&1
    chmod 600 "${CERT_DIR}/server.key"
    echo "[+] Certificado generado en ${CERT_DIR}/"
else
    echo "[i] Certificado TLS ya existente en ${CERT_DIR}/ (sin sobrescribir)."
fi

echo "[+] Todo listo. Ejecuta: docker compose up -d"
