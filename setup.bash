#!/bin/env bash

if ! [ -x "$(command -v mkcert)" ]; then
  echo "mkcert not installed!"
  exit 1
fi

sites=("my-page" "idp-service")

for site in "${sites[@]}"
do
  key_dir="$site/priv"
  if ! [ -d "$key_dir" ]; then
    mkdir "$key_dir"
  fi

  mkcert -key-file "$key_dir/key.pem" -cert-file "$key_dir/cert.pem" "$site"
done
