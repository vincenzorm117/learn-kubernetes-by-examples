# 110: Dashboards: Grafana
#
# Grafana draws graphs and dashboards from data sources such as Prometheus.
# This lesson installs both charts. Grafana's values file provisions a data
# source, so Grafana starts already connected to the Prometheus server,
# found through its Service, prometheus-server.
#
# The chart makes up a password for the user admin, and keeps it in the
# Secret grafana; Secrets store values in base64, which base64 -d turns back
# into text. The lesson then talks to Grafana's HTTP API from a busybox pod:
# /api/health needs no login, while the data source pages do, so wget puts
# the user and password into the address. The answers are JSON, which does
# not end with a new line, so each wget is followed by an echo.
#
# Run: ./run 110

helm install prometheus oci://ghcr.io/prometheus-community/charts/prometheus --version 31.3.1 --values prometheus-values.yaml --wait
helm install grafana grafana --repo https://grafana-community.github.io/helm-charts --version 15.5.0 --values grafana-values.yaml --wait
kubectl apply -f client.yaml
kubectl wait --for=condition=Ready pod/client --timeout=60s

password=$(kubectl get secret grafana -o jsonpath='{.data.admin-password}' | base64 -d)
kubectl exec client -- sh -c 'wget -q -O - http://grafana/api/health; echo'
kubectl exec client -- sh -c "wget -q -O - http://admin:$password@grafana/api/datasources; echo"
kubectl exec client -- sh -c "wget -q -O - http://admin:$password@grafana/api/datasources/uid/prometheus/health; echo"

kubectl delete -f client.yaml
helm uninstall grafana --wait
helm uninstall prometheus --wait

# TRY IT: before the uninstalls, run `kubectl port-forward service/grafana
# 3000:80` in another terminal, open http://localhost:3000, log in as admin,
# and build a graph of up in Explore.
