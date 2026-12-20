# 040: Which pods a service sends to: EndpointSlices
#
# A service does not keep a list of pods itself. Kubernetes keeps one for
# it, in EndpointSlices: the IP addresses of the ready pods that match the
# service's selector, updated whenever pods come or go. The label
# kubernetes.io/service-name ties each slice to its service.
#
# When a service seems to send nowhere, its EndpointSlices are the first
# thing to look at: a selector that matches no pods leaves them empty.
#
# The slices are updated a moment after the pods change, hence the short
# sleeps.
#
# Run: ./run 40

kubectl apply -f web.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl get pods -l app=web -o wide
sleep 2
kubectl get endpointslices -l kubernetes.io/service-name=web

kubectl scale deployment web --replicas=3
kubectl rollout status deployment/web
sleep 2
kubectl get endpointslices -l kubernetes.io/service-name=web

kubectl delete -f .

# TRY IT: change the selector in service.yaml to app=webb, apply it, and look
# at the EndpointSlices again.
