# 004: Waiting until a pod is ready
#
# Kubernetes works in the background: `kubectl run` returns as soon as the
# cluster has accepted the pod, not when it is running. `kubectl wait`
# waits until something is true, such as the pod's Ready condition, or
# gives up after --timeout. Scripts use it so that the next command does not
# run too early.
#
# Run: ./run 4

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web
kubectl delete pod web

# TRY IT: wait for a pod that does not exist, such as pod/nothing, with
# --timeout=5s. What does kubectl say?
