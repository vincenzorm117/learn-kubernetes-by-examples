# 015: Picking things by label: selectors
#
# -l (or --selector) picks things by their labels, and most kubectl commands
# take it, including delete. A selector can say:
#
#   app=shop                 the label is equal to a value
#   tier!=web                it is not equal (or the label is missing)
#   app=shop,tier=web        both must hold
#   'tier in (web,cache)'    it is one of these values
#   app                      the label is there, whatever its value
#
# This is the same mechanism that Services and Deployments use to find
# their pods, in later lessons.
#
# Run: ./run 15

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready -f pods.yaml --timeout=60s
kubectl get pods -l app=shop
kubectl get pods -l tier!=web
kubectl get pods -l app=shop,tier=web
kubectl get pods -l 'tier in (web,cache)'
kubectl delete pods -l app=blog
kubectl get pods
kubectl delete pods -l app

# TRY IT: list the pods whose tier is not cache, using 'tier notin (cache)'.
