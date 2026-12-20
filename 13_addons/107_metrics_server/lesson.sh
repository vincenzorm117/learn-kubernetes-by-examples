# 107: Measuring CPU and memory: metrics-server
#
# Kubernetes does not measure how much CPU and memory pods use until you add
# metrics-server. It asks each node every 15 seconds, and offers the numbers
# through the API server, in the API group metrics.k8s.io. `kubectl top`
# shows them, and autoscaling (lesson 108) depends on them.
#
# Cluster add-ons such as this one usually go in the namespace kube-system.
# --repo installs a chart straight from a chart repository, without adding
# the repository to Helm's list (lesson 092 does that).
#
# Straight after the install, the API group is usually not available yet:
# kubectl get apiservice shows AVAILABLE as False (FailedDiscoveryCheck)
# until metrics-server has started answering. The first numbers take about
# a minute to appear, and kubectl top says "metrics not available yet"
# until then. The waits below run in a separate
# sh, so only their first line is printed. CPU is in millicores (1000m is
# one CPU), and memory in mebibytes (Mi).
#
# Run: ./run 107

helm install metrics-server metrics-server --repo https://kubernetes-sigs.github.io/metrics-server/ --version 3.14.0 --namespace kube-system --values values.yaml --wait
kubectl get apiservice v1beta1.metrics.k8s.io

kubectl apply -f burner.yaml
kubectl wait --for=condition=Ready pod/burner pod/idler --timeout=60s
sh -c 'until kubectl top pod burner >/dev/null 2>&1 && kubectl top pod idler >/dev/null 2>&1; do sleep 5; done'

kubectl top nodes
kubectl top pods
kubectl get --raw /apis/metrics.k8s.io/v1beta1/namespaces/default/pods/idler

kubectl delete -f burner.yaml
helm uninstall metrics-server --namespace kube-system --wait

# TRY IT: run `kubectl top pods -A --sort-by=memory` to see which pods in the
# whole cluster use the most memory.
