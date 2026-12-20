# 067: Pod disruption budgets: keeping enough pods during maintenance
#
# A PodDisruptionBudget sets how many of a group of pods must stay
# available (minAvailable), or how many may be missing (maxUnavailable),
# during planned disruptions such as `kubectl drain`. Evictions that would
# break the budget are refused, and drain keeps retrying them. It does not
# protect against a node that crashes.
#
# Both pods start on k8s-learn-worker, because the other worker is cordoned
# at first. With minAvailable: 2, the first drain cannot evict either pod,
# and stops when its --timeout runs out: that command fails on purpose. With
# minAvailable: 1, each eviction is allowed as long as it leaves at least
# one ready pod. The replacements start on the other node within moments, so
# drain moves both pods over, with no need to wait here.
#
# Run: ./run 67

kubectl cordon k8s-learn-worker2
kubectl apply -f deployment.yaml -f pdb.yaml
kubectl rollout status deployment/web --timeout=60s
kubectl uncordon k8s-learn-worker2
kubectl get pdb web

kubectl drain k8s-learn-worker --pod-selector=app=web --timeout=10s

kubectl apply -f pdb-relaxed.yaml
kubectl get pdb web
kubectl drain k8s-learn-worker --pod-selector=app=web --timeout=60s
kubectl get pods -l app=web -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName

kubectl uncordon k8s-learn-worker
kubectl delete -f deployment.yaml -f pdb.yaml

# TRY IT: write the budget with maxUnavailable: 1 instead of minAvailable.
# Does the second drain behave the same?
