# 070: Pod affinity and anti-affinity: placing pods near or apart
#
# Pod affinity places a pod near other pods, chosen by their labels, and
# pod anti-affinity keeps it away from them. topologyKey says what "near"
# means: a node label, and pods are near when their nodes have the same
# value for it. With kubernetes.io/hostname, near means on the same node.
# Clusters spread over zones use topology.kubernetes.io/zone to mean the
# same zone.
#
# Both web pods follow cache onto its node. The three spread pods must each
# have a node to themselves, but only the two workers take pods (the
# control-plane node does not; lesson 071 shows why), so the third stays
# Pending.
#
# Run: ./run 70

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/cache --timeout=60s
kubectl rollout status deployment/web --timeout=60s
kubectl wait --for=jsonpath='{.status.readyReplicas}'=2 deployment/spread --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,NODE:.spec.nodeName

kubectl delete -f pods.yaml

# TRY IT: scale web to 4 replicas. Where do the new pods go?
