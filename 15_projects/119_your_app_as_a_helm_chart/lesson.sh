# 119: The app as a Helm chart
#
# The app from lesson 117 once more, now packaged as a Helm chart of your
# own (lessons 088 to 091). The folder chart/ holds:
#
#   Chart.yaml       the chart's name and version
#   values.yaml      the settings you can change: replicas, greeting, images
#   templates/       the app, its Service and ConfigMap, and its own Redis,
#                    with names taken from the release, so the chart can be
#                    installed more than once
#   NOTES.txt        what Helm prints after an install
#
# The checksum annotation changes whenever the greeting does, so an upgrade
# that changes the greeting also restarts the pods, which read their
# settings only when they start. --wait makes Helm wait until everything is
# ready.
#
# Run: ./run 119

docker build -q -t k8s-learn-counter:1.0 ../117_web_app_with_redis
kind load docker-image --name k8s-learn k8s-learn-counter:1.0

helm lint chart
helm template demo chart --set greeting=Hi | grep -E '^kind:|name: demo|GREETING'

helm install demo chart --set greeting=Hi --wait --timeout 2m
helm list
kubectl exec deployment/demo -- wget -q -O - http://demo

helm upgrade demo chart --reuse-values --set replicas=3 --set greeting=Welcome --wait --timeout 2m
kubectl get deployment demo
kubectl exec deployment/demo -- wget -q -O - http://demo
helm history demo

helm uninstall demo --wait

# TRY IT: install a second release, `helm install other chart`, next to demo.
# Which pods and Services does each one have?
