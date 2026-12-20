# 023: CPU and memory: requests and limits
#
# requests say how much CPU and memory a container needs. The scheduler
# only puts a pod on a node that still has that much to spare, and sets it
# aside for it. limits say how much it may use at most. CPU is counted in
# CPUs, where 100m (millicpu) is a tenth of one; memory in bytes, with Mi
# meaning mebibytes (1024 x 1024 bytes).
#
# A container that goes over its CPU limit is slowed down. One that goes
# over its memory limit is killed, with the reason OOMKilled (out of memory)
# and exit code 137.
#
# Run: ./run 23

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/modest --timeout=60s
kubectl get pod modest -o jsonpath='{.spec.containers[0].resources}{"\n"}'
kubectl wait --for=jsonpath='{.status.phase}'=Failed pod/hungry --timeout=60s
kubectl get pod hungry -o jsonpath='{.status.containerStatuses[0].state.terminated.reason}, exit code {.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'
kubectl delete -f pods.yaml

# TRY IT: in `kubectl describe node k8s-learn-worker`, find "Allocated
# resources" while modest runs on it, or on the other worker.
