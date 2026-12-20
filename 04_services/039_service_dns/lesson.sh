# 039: Finding services by name
#
# Nobody needs to look up a service's IP: the cluster runs a DNS server, and
# every service gets a name in it. Inside the same namespace the short name
# works, web here. From anywhere in the cluster the full name works:
# web.default.svc.cluster.local, that is the service, its namespace, then
# svc.cluster.local.
#
# A pod's /etc/resolv.conf points at the cluster's DNS server, and its search
# line is why the short name works. nslookup asks the DNS server directly; the
# final dot in the name tells it the name is complete, so it does not try the
# search list first.
#
# Run: ./run 39

kubectl apply -f web.yaml -f client.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl wait --for=condition=Ready pod/client --timeout=60s

kubectl exec client -- wget -q -O - http://web
kubectl exec client -- wget -q -O - http://web.default
kubectl exec client -- wget -q -O - http://web.default.svc.cluster.local
kubectl exec client -- cat /etc/resolv.conf
kubectl exec client -- nslookup web.default.svc.cluster.local.

# There is no service called db.
# kubectl exec client -- wget -q -O - http://db  # ERROR: bad address 'db'

kubectl delete -f .

# TRY IT: compare the address nslookup gives with the CLUSTER-IP column of
# `kubectl get service web`.
