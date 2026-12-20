# 036: StatefulSets: pods with a fixed identity
#
# A Deployment's pods are interchangeable, with random names. A
# StatefulSet's pods each have an identity: they are numbered db-0, db-1,
# db-2, started one at a time in that order, and a pod that is replaced
# gets the same name back. Each can also keep its own storage (lesson 060).
# Databases and other programs that keep data use them.
#
# nginx stands in for a database here; section 12 runs real ones.
#
# Run: ./run 36

kubectl apply -f statefulset.yaml
kubectl rollout status statefulset/db
kubectl get pods -l app=db
kubectl delete pod db-1
kubectl wait --for=condition=Ready pod/db-1 --timeout=60s
kubectl get pods -l app=db
kubectl delete -f statefulset.yaml

# TRY IT: scale the StatefulSet down to 1 with kubectl scale. Which pods
# are removed, and in which order?
