#!/usr/bin/env bash
# Ejecutar desde Ventas y Gerencia. Pasar la URL del .exe si el servidor de prueba está activo.
set -u

for url in http://itla.edu.do/ http://www.facebook.com/; do
    printf '\n%s\n' "$url"
    if response=$(curl -4sS -m 10 -i "$url"); then
        printf '%s\n' "$response" | awk 'NR == 1 || /^[Ll]ocation:/ || /^[Ss]erver:/'
        printf '%s\n' "$response" | grep -io '<title>[^<]*' | sed 's/^<[Tt][Ii][Tt][Ll][Ee]>//'
    fi
done

if [[ $# -gt 0 ]]; then
    printf '\n%s\n' "$1"
    curl -4fS -m 10 -o /dev/null -w 'HTTP %{http_code} | bytes recibidos %{size_download}\n' "$1"
fi
