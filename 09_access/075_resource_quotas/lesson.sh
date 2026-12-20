# 075: Resource quotas: limits for a whole namespace
#
# A ResourceQuota caps what a namespace may use in total: how many pods,
# services or other things, and how much CPU and memory its pods may ask
# for. The API server refuses anything that would go over the cap, so the
# pod is never made. Once a quota counts memory requests, every new pod in
# the namespace must say how much memory it requests.
#
# Run: ./run 75

kubectl apply -f quota.yaml
kubectl run one -n learn-quota --image=nginx:1.30-alpine --overrides='{"spec":{"containers":[{"name":"one","image":"nginx:1.30-alpine","resources":{"requests":{"memory":"100Mi"}}}]}}'
kubectl run two -n learn-quota --image=nginx:1.30-alpine --overrides='{"spec":{"containers":[{"name":"two","image":"nginx:1.30-alpine","resources":{"requests":{"memory":"100Mi"}}}]}}'
kubectl describe quota small -n learn-quota

# A third pod would be one too many.
# kubectl run three -n learn-quota --image=nginx:1.30-alpine --overrides='{"spec":{"containers":[{"name":"three","image":"nginx:1.30-alpine","resources":{"requests":{"memory":"10Mi"}}}]}}'  # ERROR: exceeded quota: small

# A pod that does not say how much memory it requests is refused.
# kubectl delete pod two -n learn-quota; kubectl run plain -n learn-quota --image=nginx:1.30-alpine  # ERROR: must specify requests.memory

kubectl delete -f quota.yaml

# TRY IT: delete pod two, and start a pod that requests 200Mi. Why is it
# refused, when there is room for one more pod?
