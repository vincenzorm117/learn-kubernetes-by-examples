# 120: The whole stack: Traefik, the app and Redis
#
# The last lesson runs a small but complete setup, the way it is often done
# for real:
#
#   Traefik     installed with its Helm chart (lessons 092, 093 and 103), in
#               its own namespace, learn-traefik. It receives the requests
#               from outside the cluster on port 30080.
#   ingress     an Ingress (lesson 103) that tells Traefik to send every
#               request to the app's Service
#   the app     from lesson 117, with two replicas, probes and resources,
#               behind a Service that only the cluster can reach
#   Redis       where the app keeps its count
#
# Traefik notices the new Ingress by itself, which can take a moment, so
# curl retries until it gets an answer (-f treats a 404 as a failure).
#
# Taking it all down again means uninstalling the chart and deleting its
# namespace, and also deleting the resource types (CRDs) that the chart
# added, because Helm never removes those itself. `helm show crds` prints
# exactly the chart's CRDs, so they can be deleted from that list.
#
# While it installs those CRDs, Helm may print a line starting with
# "Warning: x-kubernetes-list-type". That is the API server commenting on
# how one of Traefik's CRDs is written; it does no harm.
#
# Run: ./run 120

helm install traefik oci://ghcr.io/traefik/helm/traefik --version 43.3.0 --namespace learn-traefik --create-namespace --values traefik-values.yaml --wait --timeout 3m

docker build -q -t k8s-learn-counter:1.0 ../117_web_app_with_redis
kind load docker-image --name k8s-learn k8s-learn-counter:1.0

kubectl apply -f redis.yaml -f app.yaml -f ingress.yaml
kubectl rollout status deployment/redis --timeout=120s
kubectl rollout status deployment/counter --timeout=120s
kubectl get ingress counter

curl -sf --retry 10 --retry-all-errors --retry-delay 1 http://localhost:30080/
curl -sf http://localhost:30080/
curl -sf http://localhost:30080/

kubectl delete -f ingress.yaml -f app.yaml -f redis.yaml
helm uninstall traefik --namespace learn-traefik --wait
kubectl delete namespace learn-traefik
helm show crds oci://ghcr.io/traefik/helm/traefik --version 43.3.0 | kubectl delete -f -

# TRY IT: add a second path to the Ingress, /hello, that goes to a plain
# nginx Deployment and Service, and curl both paths.
