# 044: ExternalName services: an alias
#
# An ExternalName service has no pods and no address. Its name is an alias
# (a CNAME, in DNS terms) for another name. The usual use is a database that
# lives outside the cluster: programs inside use a short service name, and
# moving the database means changing only the service.
#
# To keep this lesson inside the cluster, the alias shop-db points at the web
# service instead of an outside machine.
#
# Run: ./run 44

kubectl apply -f web.yaml -f client.yaml -f service.yaml -f alias.yaml
kubectl rollout status deployment/web
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl get service shop-db
kubectl exec client -- nslookup shop-db.default.svc.cluster.local.
kubectl exec client -- wget -q -O - http://shop-db

kubectl delete -f .

# TRY IT: point externalName at a name outside the cluster, such as
# example.com, and look it up with nslookup.
