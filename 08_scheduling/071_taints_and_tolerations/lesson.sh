# 071: Taints and tolerations: keeping pods off a node
#
# A taint on a node keeps away every pod that does not tolerate it. It is
# the opposite of a nodeSelector: the node chooses which pods it accepts.
# A taint is key=value:effect, where the effect is NoSchedule (no new pods),
# PreferNoSchedule (only if there is no other place) or NoExecute (also
# evict pods already there). A pod's tolerations list the taints it accepts.
#
# The control-plane node has a taint, which is why your pods never run
# there. Here k8s-learn-worker2 gets a taint too. Both pods ask for that
# node, but only tolerant tolerates the taint, so plain stays Pending. A
# toleration only allows a node; it does not choose one, which is why both
# pods also have a nodeSelector. A taint followed by - removes it.
#
# Run: ./run 71

kubectl get node k8s-learn-control-plane -o jsonpath='{.spec.taints}{"\n"}'
kubectl taint node k8s-learn-worker2 dedicated=gpu:NoSchedule
kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/tolerant --timeout=60s
kubectl wait --for=condition=PodScheduled=False pod/plain --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,NODE:.spec.nodeName

kubectl delete -f pods.yaml
kubectl taint node k8s-learn-worker2 dedicated=gpu:NoSchedule-

# TRY IT: while plain is Pending, remove the taint. What happens to plain?
