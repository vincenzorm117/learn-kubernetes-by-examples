# 010: What can go in the cluster: api-resources and explain
#
# Everything in a cluster is a resource of some kind: pods, nodes, and dozens
# more that later lessons use. `kubectl api-resources` lists the kinds, with
# their short names (po for pods, no for nodes) and whether each lives in a
# namespace. `kubectl explain` describes any kind, or any field in it, as
# documentation built into the cluster.
#
# Run: ./run 10

kubectl api-resources | head -n 12
kubectl get po
kubectl explain pod | head -n 20
kubectl explain pod.spec.restartPolicy

# kubectl explain pod.spec.colour  # ERROR: field "colour" does not exist

# TRY IT: run `kubectl explain pod.spec --recursive | less` to page through
# every field a pod can have.
