# 106: Certificates for HTTPS: cert-manager
#
# HTTPS needs a certificate and its private key. cert-manager makes and
# renews them for you: you describe the certificate you want in a
# Certificate resource, and it asks an issuer to sign one and stores it in
# a Secret, ready for an Ingress, a Gateway or your own pods to use.
#
# Issuers can be public services such as Let's Encrypt. This lesson uses a
# self-signed ClusterIssuer, which needs no outside service. cert-manager is
# usually installed in a namespace called cert-manager; this course names
# the namespaces it makes learn-..., so it goes in learn-cert-manager, which
# --create-namespace makes. The certificate itself is read with openssl, in a
# pod that mounts the Secret and installs openssl when it starts. A
# self-signed certificate is its own issuer, so subject and issuer match.
#
# Run: ./run 106

helm install cert-manager oci://quay.io/jetstack/charts/cert-manager --version v1.22.0 --namespace learn-cert-manager --create-namespace --values values.yaml --wait
kubectl get pods -n learn-cert-manager

kubectl apply -f issuer.yaml
kubectl wait --for=condition=Ready clusterissuer/learn-selfsigned --timeout=60s
kubectl apply -f certificate.yaml
kubectl wait --for=condition=Ready certificate/hello --timeout=60s
kubectl get certificate hello
kubectl describe secret hello-tls

kubectl apply -f reader.yaml
kubectl wait --for=condition=Ready pod/reader --timeout=60s
kubectl exec reader -- openssl x509 -in /tls/tls.crt -noout -subject -issuer -ext subjectAltName
kubectl exec reader -- openssl x509 -in /tls/tls.crt -noout -startdate -enddate

kubectl delete -f reader.yaml -f certificate.yaml -f issuer.yaml

# Deleting a Certificate leaves its Secret in place, so it goes separately.
kubectl delete secret hello-tls
helm uninstall cert-manager --namespace learn-cert-manager --wait
kubectl delete namespace learn-cert-manager

# TRY IT: change duration to 720h, apply certificate.yaml again, and see how
# cert-manager replaces the certificate in the Secret.
