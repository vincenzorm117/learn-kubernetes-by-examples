# 066: Taking a node out of service: cordon and drain
#
# Before maintenance on a node, you stop new pods from landing on it, and
# move the pods it has elsewhere. `kubectl cordon` marks a node
# unschedulable: the pods already there keep running, but no new ones
# arrive. `kubectl drain` cordons the node and then evicts its pods, so that
# their Deployments start replacements on other nodes. `kubectl uncordon`
# puts the node back into service.
#
# For real maintenance you would drain everything, with
# --ignore-daemonsets. Here --pod-selector limits the drain to this lesson's
# pods, so the rest of the cluster is left alone.
#
# Run: ./run 66

kubectl cordon k8s-learn-worker2
kubectl get nodes
kubectl apply -f deployment.yaml
kubectl rollout status deployment/web --timeout=60s
kubectl get pods -l app=web -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName

kubectl uncordon k8s-learn-worker2
kubectl drain k8s-learn-worker --pod-selector=app=web
kubectl rollout status deployment/web --timeout=60s
kubectl get pods -l app=web -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName

kubectl uncordon k8s-learn-worker
kubectl delete -f deployment.yaml

# TRY IT: drain k8s-learn-worker again, without --pod-selector, and read why
# it refuses. Remember to uncordon it afterwards.
