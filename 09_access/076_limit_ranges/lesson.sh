# 076: Limit ranges: defaults and maximums for each container
#
# A LimitRange sets rules for each container in a namespace: defaults for
# requests and limits (lesson 023), filled in when a pod leaves them out,
# and the smallest and largest values allowed. The defaults are written
# into the pod when it is made, as if you had written them yourself.
#
# Run: ./run 76

kubectl apply -f limits.yaml
kubectl run plain -n learn-limits --image=nginx:1.30-alpine
kubectl get pod plain -n learn-limits -o jsonpath='{.spec.containers[0].resources}{"\n"}'

# Asking for more than the maximum is refused.
# kubectl run big -n learn-limits --image=nginx:1.30-alpine --overrides='{"spec":{"containers":[{"name":"big","image":"nginx:1.30-alpine","resources":{"limits":{"memory":"1Gi"}}}]}}'  # ERROR: maximum memory usage per Container is 256Mi

kubectl delete -f limits.yaml

# TRY IT: add a cpu default of 200m to the LimitRange, and look at the
# resources of a new pod again.
