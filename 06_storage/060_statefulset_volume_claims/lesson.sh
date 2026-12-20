# 060: A volume for each pod of a StatefulSet
#
# A deployment's pods are interchangeable, so they cannot each have their
# own claim. A StatefulSet can: volumeClaimTemplates makes one claim per
# pod, named after the template and the pod, and a pod that is replaced gets
# its own claim back. That is how databases keep their data per copy.
#
# Deleting the StatefulSet leaves the claims, and so the data, in place; they
# must be deleted separately.
#
# Run: ./run 60

kubectl apply -f statefulset.yaml
kubectl rollout status statefulset/db
kubectl get pvc
kubectl exec db-0 -- sh -c 'echo "I am db-0" > /data/who.txt'
kubectl exec db-1 -- sh -c 'echo "I am db-1" > /data/who.txt'

kubectl delete pod db-0
kubectl wait --for=condition=Ready pod/db-0 --timeout=60s
kubectl exec db-0 -- cat /data/who.txt

kubectl delete -f statefulset.yaml
kubectl get pvc
kubectl delete pvc data-db-0 data-db-1

# TRY IT: scale the StatefulSet down to 1 and back to 2. Does db-1 get its
# old data back?
