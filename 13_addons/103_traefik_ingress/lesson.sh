# 103: An ingress controller: Traefik
#
# An Ingress is a set of rules for HTTP traffic coming into the cluster,
# such as "requests for the host hello.example go to the Service hello".
# Kubernetes stores Ingress rules but does nothing with them by itself: an
# ingress controller, a web proxy running in the cluster, reads them and
# does the routing. Traefik is a popular one, and Helm installs it.
#
# values.yaml makes Traefik reachable on port 30080 of your machine. Every
# request goes to that one port, and the Host header picks the rule, so curl
# sets it with -H. A host with no rule gets 404 from Traefik itself.
#
# The chart also brings Traefik's own resource types (CRDs). This lesson uses
# only the standard Ingress, so --skip-crds leaves them out. Traefik needs a
# moment to notice a new Ingress, so the first curl retries until it works.
#
# Run: ./run 103

helm install traefik oci://ghcr.io/traefik/helm/traefik --version 43.3.0 --values values.yaml --skip-crds --wait
kubectl get pods -l app.kubernetes.io/name=traefik
kubectl get service traefik
kubectl get ingressclass

kubectl apply -f app.yaml -f ingress.yaml
kubectl rollout status deployment/hello
kubectl get ingress hello

curl -s --fail --retry 10 --retry-all-errors --retry-delay 1 -H 'Host: hello.example' http://localhost:30080/ | grep '<title>'
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: other.example' http://localhost:30080/

kubectl delete -f ingress.yaml -f app.yaml
helm uninstall traefik --wait

# TRY IT: add a second host to the rules, such as www.hello.example, apply
# it, and curl it before the uninstall.
