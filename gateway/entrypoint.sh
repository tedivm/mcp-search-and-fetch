#!/bin/sh
set -e

DOMAIN=${DOMAIN:-localhost}
sed "s|__DOMAIN__|${DOMAIN}|g" /gateway/landing.html > /usr/share/nginx/html/index.html

exec nginx -g 'daemon off;'
