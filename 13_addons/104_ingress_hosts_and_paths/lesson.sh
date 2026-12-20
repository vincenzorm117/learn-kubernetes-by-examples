# 104: Routing by host and by path
#
# One Ingress can hold many rules. Each rule matches a host, and within it
# each path sends requests to a Service. With pathType: Prefix, the path
# /apple matches /apple and everything under it, such as /apple/. The
# request goes to the Service unchanged, path and all, so here each web
# server has a page at /apple/ or /banana/ as well as at /.
#
# A request that matches no rule gets 404 from Traefik, before it reaches
# any Service.
#
# Run: ./run 104

helm install traefik oci://ghcr.io/traefik/helm/traefik --version 43.3.0 --values values.yaml --skip-crds --wait
kubectl apply -f apps.yaml -f ingress.yaml
kubectl rollout status deployment/apple
kubectl rollout status deployment/banana
kubectl describe ingress fruit

curl -s --fail --retry 10 --retry-all-errors --retry-delay 1 -H 'Host: shop.example' http://localhost:30080/apple/
curl -s -H 'Host: shop.example' http://localhost:30080/banana/
curl -s -H 'Host: banana.example' http://localhost:30080/
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: shop.example' http://localhost:30080/cherry/

kubectl delete -f ingress.yaml -f apps.yaml
helm uninstall traefik --wait

# TRY IT: change the /apple path's pathType to Exact, apply the Ingress
# again, and compare what /apple and /apple/ give.
