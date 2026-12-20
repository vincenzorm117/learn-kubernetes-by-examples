# 105: The Gateway API
#
# The Gateway API is the newer way to describe traffic coming into a
# cluster. It splits what an Ingress does over several resources, each for a
# different person:
#
#   GatewayClass   which controller does the work (here Traefik)
#   Gateway        a place where traffic comes in: ports and protocols
#   HTTPRoute      rules that send requests from a Gateway to Services
#
# These resource types are not built into Kubernetes. They are installed
# from the Gateway API project as CRDs (custom resource definitions), here
# version 1.7.0, which Traefik 3.8 expects. The chart then makes the
# GatewayClass traefik and the Gateway traefik-gateway, and the lesson adds
# an HTTPRoute. The route's status says whether the Gateway accepted it.
#
# Run: ./run 105

kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
helm install traefik oci://ghcr.io/traefik/helm/traefik --version 43.3.0 --values values.yaml --skip-crds --wait
kubectl get gatewayclass
kubectl get gateway

kubectl apply -f app.yaml -f route.yaml
kubectl rollout status deployment/hello
kubectl wait --for=jsonpath='{.status.parents[0].conditions[?(@.type=="Accepted")].status}'=True httproute/hello --timeout=60s
kubectl get httproute hello

curl -s --fail --retry 10 --retry-all-errors --retry-delay 1 -H 'Host: hello.example' http://localhost:30080/ | grep '<title>'
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: other.example' http://localhost:30080/

kubectl delete -f route.yaml -f app.yaml
helm uninstall traefik --wait
kubectl delete -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml

# TRY IT: run a second Deployment and Service, and list both under
# backendRefs with weight: 90 and weight: 10. Then curl twenty times.
