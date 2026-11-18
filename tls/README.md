
Please use the following steps under tls folder

My server name is **saturn**, please change it accordingly.

Create CA Cert (Do it once), and the cert is valid for 10 years
```
cd tls

openssl req -x509 -new -nodes -newkey rsa:4096 -sha256 -days 3650 \
  -keyout saturn-local-ca.key.pem -out saturn-local-ca.cert.pem \
  -subj "/CN=Saturn Local Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"
```

Create server key and csr
```
openssl req -new -nodes -newkey rsa:2048 \
  -keyout saturn-local-server.key.pem -out saturn-local-server.csr \
  -subj "/CN=saturn"
```

Set the server extension (Important: CA:FALSE and SAN)
For Node IP, get the internal ip from ```kubectl get node -o wide```
```
cat > saturn-local-server.ext <<'EOF'
basicConstraints=critical,CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=@alt_names

[alt_names]
DNS.1 = saturn
DNS.2 = localhost
IP.1  = 127.0.0.1
IP.2 = <Node IP>
EOF
```

Use CA cert to sign the server cert, the cert is valid in 5 years
```
openssl x509 -req -in saturn-local-server.csr \
  -CA saturn-local-ca.cert.pem -CAkey saturn-local-ca.key.pem -CAcreateserial \
  -out saturn-local-server.cert.pem -days 1825 -sha256 \
  -extfile saturn-local-server.ext
```

Check the result
```
openssl verify -CAfile saturn-local-ca.cert.pem saturn-local-server.cert.pem

openssl x509 -in saturn-local-server.cert.pem -noout -text \
  | grep -A1 -E "Basic Constraints|Subject Alternative Name"
```

Optional, combine the certs if you need the full one
```
cat saturn-local-server.key.pem saturn-local-server.cert.pem saturn-local-ca.cert.pem \
  > saturn-local-server.full.pem
```