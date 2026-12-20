# 043: Headless services
#
# With clusterIP: None, a service gets no address of its own and does no
# spreading. Instead, its DNS name answers with the address of every ready
# pod, and the client picks. Databases that run several copies use this, so
# that clients can reach each copy, and StatefulSets (lesson 036) need it to
# give each pod a name of its own.
#
# Run: ./run 43

kubectl apply -f web.yaml -f client.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl get service web-headless
kubectl get pods -l app=web -o wide
kubectl exec client -- nslookup web-headless.default.svc.cluster.local.

kubectl delete -f .

# TRY IT: scale the deployment to 3 and run the nslookup again.
