# 019: Several containers in one pod
#
# A pod can hold several containers. They always run on the same node, and
# share one network: one IP address, so they reach each other at
# localhost. Usually a pod has one main container, plus helpers that only
# make sense next to it.
#
# With more than one container, -c chooses which one `kubectl exec` and
# `kubectl logs` mean. READY shows 2/2 when both are ready.
#
# sleep ignores the signal Kubernetes sends to stop a container, so
# deleting the pod would wait 30 seconds before forcing it; --now cuts that
# wait short (lesson 065 explains).
#
# Run: ./run 19

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/duo --timeout=60s
kubectl get pod duo
kubectl exec duo -c helper -- wget -q -O - http://localhost | head -n 4
kubectl logs duo -c web | head -n 3
kubectl delete -f pod.yaml --now

# TRY IT: run `kubectl exec duo -- hostname` without -c. Which container
# does kubectl pick, and what does it tell you?
