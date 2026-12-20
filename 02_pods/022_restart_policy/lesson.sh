# 022: When containers are started again: restartPolicy
#
# restartPolicy decides what happens when a pod's program exits:
#
#   Always      start it again, even after success (the default, for servers)
#   OnFailure   start it again only if it failed (exit code other than 0)
#   Never       leave it; the pod is finished, as Succeeded or Failed
#
# The container is started again in the same pod, on the same node, and
# RESTARTS counts how often. Kubernetes waits longer after each restart: 10
# seconds, then 20, 40 and so on, up to five minutes. While it waits, the
# status says CrashLoopBackOff.
#
# The waits below wait until each pod has been restarted once, or has
# finished.
#
# Run: ./run 22

kubectl apply -f pods.yaml
kubectl wait --for=jsonpath='{.status.containerStatuses[0].restartCount}'=1 pod/always pod/on-failure --timeout=60s
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/on-failure-ok --timeout=60s
kubectl wait --for=jsonpath='{.status.phase}'=Failed pod/never --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,POLICY:.spec.restartPolicy,PHASE:.status.phase
kubectl delete -f pods.yaml

# TRY IT: apply pods.yaml and run `kubectl get pods` every 20 seconds or so
# for two minutes. Watch RESTARTS and STATUS of the first two.
