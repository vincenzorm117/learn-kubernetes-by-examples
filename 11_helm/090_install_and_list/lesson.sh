# 090: Installing a chart
#
# `helm install` renders a chart and sends the result to the cluster, as a
# release with the name you give it. --wait waits until what it made is
# ready, for at most --timeout. `helm list` shows the releases in the
# namespace, and `helm status` shows one.
#
# Helm keeps each release's details in a Secret in the same namespace, so
# Helm needs nothing outside the cluster to remember what it installed.
# `helm get` reads them back: the values given at install time, or the
# manifests that were sent. `helm uninstall` removes the release and
# everything it made.
#
# Run: ./run 90

helm install demo hello --wait --timeout 60s
helm list
helm status demo
kubectl get deployments -l app.kubernetes.io/instance=demo
kubectl get secrets -l owner=helm
helm get manifest demo | head -n 12

# A release name can be in use only once in a namespace.
# helm install demo hello  # ERROR: cannot reuse a name that is still in use

helm uninstall demo
helm list

# TRY IT: install it with `--set replicas=2`, then compare `helm get values
# demo` with `helm get values demo --all`.
