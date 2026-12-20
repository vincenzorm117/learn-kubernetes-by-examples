# 042: LoadBalancer services, and why this one stays pending
#
# In a cloud, a LoadBalancer service asks the cloud provider for a load
# balancer with its own public address, which then sends traffic to the
# service's node ports. The address appears in the EXTERNAL-IP column.
#
# kind has no cloud provider, so nothing hands out an address, and the
# EXTERNAL-IP stays <pending> for ever. The rest still works, because a
# LoadBalancer service is also a NodePort service: here on port 30080.
# Tools such as MetalLB, or kind's cloud-provider-kind, can fill the gap on
# clusters outside a cloud.
#
# Run: ./run 42

kubectl apply -f web.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl get service web
curl -s --retry 10 --retry-all-errors --retry-delay 1 http://localhost:30080

kubectl delete -f .

# TRY IT: run `kubectl describe service web` and look at what it says about
# the load balancer.
