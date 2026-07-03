#!/bin/sh
set -e

sed -i 's/server 127.0.0.1:3000;/server [::1]:3000;/' /etc/nginx/nginx.conf
node dist/index.js &
APP_PID=$!
nginx -g 'daemon off;'
wait $APP_PID
