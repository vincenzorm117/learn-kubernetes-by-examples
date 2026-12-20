# 108: Scaling on CPU use: the HorizontalPodAutoscaler
#
# A HorizontalPodAutoscaler (HPA) changes a Deployment's number of replicas
# to match the load. Every 15 seconds it compares the pods' average CPU use,
# from metrics-server (lesson 107), with the target: a percentage of what
# the pods request. If they use more, it adds pods, up to maxReplicas; if
# they use less, it removes pods again, but only after five calm minutes, so
# that a short dip does not undo the work.
#
# Until the first numbers come in, the HPA shows the CPU use as <unknown>.
# Then the load pods start, and within a minute or two the HPA adds pods.
# The waits run in a separate sh, so only their first line is printed, and
# they give up after a few minutes. How many pods you end up with depends on
# how fast your machine is.
#
# Run: ./run 108

helm install metrics-server metrics-server --repo https://kubernetes-sigs.github.io/metrics-server/ --version 3.14.0 --namespace kube-system --values values.yaml --wait

kubectl apply -f app.yaml -f hpa.yaml
kubectl rollout status deployment/web
kubectl get hpa web
sh -c 'for i in $(seq 60); do kubectl get hpa web -o jsonpath="{.status.currentMetrics[0].resource.current.averageUtilization}" | grep -q . && exit; sleep 5; done; exit 1'
kubectl get hpa web

kubectl apply -f load.yaml
sh -c 'for i in $(seq 60); do [ "$(kubectl get hpa web -o jsonpath="{.status.currentReplicas}")" -gt 1 ] && exit; sleep 5; done; exit 1'
kubectl rollout status deployment/web
kubectl get hpa web
kubectl get pods -l app=web
kubectl describe hpa web | grep SuccessfulRescale

kubectl delete -f load.yaml -f hpa.yaml -f app.yaml
helm uninstall metrics-server --namespace kube-system --wait

# TRY IT: delete only load.yaml, wait six minutes, and watch the HPA bring
# web back down to one pod with `kubectl get hpa web --watch`.
