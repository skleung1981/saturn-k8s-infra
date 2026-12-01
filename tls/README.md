
Run the following steps in the tls folder.

My server name is **saturn**, please change it accordingly.

Create the CA cert (do this once). The cert is valid for 10 years.
```bash
cd tls

openssl req -x509 -new -nodes -newkey rsa:4096 -sha256 -days 3650 \
  -keyout saturn-local-ca.key.pem -out saturn-local-ca.cert.pem \
  -subj "/CN=Saturn Local Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"
```

Create the server key and CSR:
```bash
openssl req -new -nodes -newkey rsa:2048 \
  -keyout saturn-local-server.key.pem -out saturn-local-server.csr \
  -subj "/CN=saturn"
```

Set the server extensions (important: CA:FALSE and SAN).
For the node IP, get the internal IP from `kubectl get node -o wide`.
```bash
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

Use the CA cert to sign the server cert. The cert is valid for 5 years.
```bash
openssl x509 -req -in saturn-local-server.csr \
  -CA saturn-local-ca.cert.pem -CAkey saturn-local-ca.key.pem -CAcreateserial \
  -out saturn-local-server.cert.pem -days 1825 -sha256 \
  -extfile saturn-local-server.ext
```

Check the result:
```bash
openssl verify -CAfile saturn-local-ca.cert.pem saturn-local-server.cert.pem

openssl x509 -in saturn-local-server.cert.pem -noout -text \
  | grep -A1 -E "Basic Constraints|Subject Alternative Name"
```

Optionally, combine the certs if you need the full chain:
```bash
cat saturn-local-server.key.pem saturn-local-server.cert.pem saturn-local-ca.cert.pem \
  > saturn-local-server.full.pem
```