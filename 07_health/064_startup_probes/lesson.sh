# 064: Startup probes: giving a slow program time to start
#
# A strict liveness probe would restart a slow program before it has even
# finished starting. A startup probe runs first, and the liveness and
# readiness probes only begin once it has passed. Until then, failures of
# the startup probe are expected; only after failureThreshold of them does
# the kubelet give up and restart the container.
#
# Here the program needs 8 seconds, and the startup probe allows 30. The pod
# becomes ready without a single restart, even though its liveness probe
# allows no failures at all.
#
# Run: ./run 64

kubectl apply -f pod.yaml
kubectl get pod slow
kubectl wait --for=condition=Ready pod/slow --timeout=60s
kubectl get pod slow
kubectl delete -f pod.yaml --now

# TRY IT: remove the startupProbe and run the lesson again. What happens to
# RESTARTS, and why?
