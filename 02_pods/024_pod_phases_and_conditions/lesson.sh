# 024: A pod's phase and conditions
#
# Every pod is in one phase, a summary of where it is:
#
#   Pending     accepted, but not running yet: no node, or still starting
#   Running     on a node, with at least one container running
#   Succeeded   all containers finished with exit code 0
#   Failed      all containers finished, at least one of them in failure
#
# Conditions are more detailed yes-or-no facts, each True or False, such
# as PodScheduled (it has a node), Initialized, ContainersReady and Ready
# (it can serve requests). `kubectl wait --for=condition=Ready` waits for one of
# these.
#
# Run: ./run 24

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/running --timeout=60s
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/succeeded --timeout=60s
kubectl wait --for=jsonpath='{.status.phase}'=Failed pod/failed --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
kubectl get pod running -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
kubectl get pod pending -o jsonpath='{range .status.conditions[*]}{.type}={.status} ({.reason}){"\n"}{end}'
kubectl delete -f pods.yaml

# TRY IT: what does the STATUS column of plain `kubectl get pods` show for
# each pod? It is more detailed than the phase.
