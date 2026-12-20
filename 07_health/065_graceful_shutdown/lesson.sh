# 065: Stopping gracefully
#
# When a pod is deleted, the kubelet first runs each container's preStop
# hook, if it has one. Then it sends SIGTERM to the container's main
# program, which should finish its work and exit. Whatever is still running
# when the grace period ends (terminationGracePeriodSeconds, 30 by default)
# is killed with SIGKILL. `kubectl delete` waits until the pod is gone.
#
# stubborn ignores SIGTERM, so it takes the whole grace period of 5
# seconds. polite has a preStop hook that takes 2 seconds, and then exits
# as soon as SIGTERM arrives. The times are printed in whole seconds, so
# they can be one second off.
#
# Run: ./run 65

kubectl apply -f stubborn.yaml -f polite.yaml
kubectl wait --for=condition=Ready pod/stubborn pod/polite --timeout=60s

start=$(date +%s)
kubectl delete -f stubborn.yaml
echo "stubborn took $(( $(date +%s) - start )) seconds"

start=$(date +%s)
kubectl delete -f polite.yaml
echo "polite took $(( $(date +%s) - start )) seconds"

# TRY IT: remove terminationGracePeriodSeconds from stubborn.yaml. How long
# does deleting it take now?
