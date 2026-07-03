#!/bin/sh
set -e

DOMAIN=${DOMAIN:-localhost}
sed "s|__DOMAIN__|${DOMAIN}|g" /gateway/landing.html > /usr/share/nginx/html/index.html
cp /gateway/theme.css /usr/share/nginx/html/theme.css

exec nginx -g 'daemon off;'
