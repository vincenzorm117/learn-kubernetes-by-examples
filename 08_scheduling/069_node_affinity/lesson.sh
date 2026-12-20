# 069: Node affinity: richer rules for choosing nodes
#
# Node affinity does what nodeSelector does, with more say. Each rule tests
# a label with an operator: In, NotIn, Exists, DoesNotExist, Gt or Lt.
# Rules under requiredDuringScheduling... must hold, or the pod stays
# Pending. Rules under preferredDuringScheduling... only add points, by
# their weight, when the scheduler compares nodes. IgnoredDuringExecution
# means that a pod already running stays, even if its node's labels change.
#
# The two workers get zone=a and zone=b. zoned may only use nodes that have
# a zone label other than a, so all three of its pods land on
# k8s-learn-worker2. hopeful prefers zone=c, which no node has, and still
# runs.
#
# Run: ./run 69

kubectl label node k8s-learn-worker zone=a
kubectl label node k8s-learn-worker2 zone=b
kubectl apply -f pods.yaml
kubectl rollout status deployment/zoned --timeout=60s
kubectl wait --for=condition=Ready pod/hopeful --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName

kubectl delete -f pods.yaml
kubectl label node k8s-learn-worker zone-
kubectl label node k8s-learn-worker2 zone-

# TRY IT: change hopeful's preference to zone In ["a"]. Which node does it
# pick now? Run it a few times.
