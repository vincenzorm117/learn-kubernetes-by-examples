# 037: Owners and garbage collection
#
# Things that another resource made record it as their owner, in
# metadata.ownerReferences: a Deployment owns its ReplicaSets, and a
# ReplicaSet owns its pods. When an owner is deleted, Kubernetes deletes
# what it owned too. This is called garbage collection, and it is why
# deleting a Deployment removes its pods.
#
# --cascade=orphan deletes only the owner, and leaves what it owned in
# place, without an owner.
#
# Run: ./run 37

kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl get replicasets -l app=web -o jsonpath='{.items[0].metadata.ownerReferences[0].kind}/{.items[0].metadata.ownerReferences[0].name}{"\n"}'
kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.ownerReferences[0].kind}{"\n"}'
kubectl delete deployment web --cascade=orphan
kubectl get deployments,replicasets,pods -l app=web
kubectl delete replicasets -l app=web
kubectl wait --for=delete pod -l app=web --timeout=60s
kubectl get pods -l app=web

# TRY IT: after deleting the Deployment with --cascade=orphan, apply
# deployment.yaml again. Does it make a new ReplicaSet, or adopt the old one?
