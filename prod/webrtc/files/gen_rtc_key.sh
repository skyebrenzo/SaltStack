#!/usr/bin/env bash
cert_prefix=rtcservice
bitlength=4096

function crop {
    local f=$1
    grep -v -e "^---.*---$"  ${f} | tr -d '\n'
}

openssl genrsa -out "${cert_prefix}_privatekey.pem" $bitlength
openssl req -newkey rsa:$bitlength -x509 -key "${cert_prefix}_privatekey.pem" -out "${cert_prefix}_publickey.cer" -subj "/C=US/ST=NY/L=NY/O=Symphony/OU=SymphonyRTC/CN=RTCSERVICE" 
openssl pkcs8 -topk8 -nocrypt -in "${cert_prefix}_privatekey.pem" -out "${cert_prefix}_privatekey.pkcs8"
openssl x509 -pubkey -noout -in "${cert_prefix}_publickey.cer"  > "${cert_prefix}_publickey.pem"

echo -n "$(crop ${cert_prefix}_privatekey.pkcs8)" > ${cert_prefix}_privatekey_cropped.pkcs8
