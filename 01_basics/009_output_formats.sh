# 009: Choosing what kubectl prints
#
# -o picks how `kubectl get` prints things:
#
#   -o wide            a few more columns
#   -o yaml, -o json   everything the cluster knows about it
#   -o name            kind/name only
#   -o jsonpath=...    just the fields you name; each dot goes one level
#                      deeper, and [0] picks the first item of a list
#   -o custom-columns  a table with columns you choose
#
# Run: ./run 9

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web -o wide
kubectl get pod web -o yaml | head -n 20
kubectl get pod web -o name
kubectl get pod web -o jsonpath='{.status.podIP}{"\n"}'
kubectl get pod web -o jsonpath='{.spec.containers[0].image}{"\n"}'
kubectl get pod web -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName,PHASE:.status.phase
kubectl delete pod web

# TRY IT: print the time the pod started, from .status.startTime.
