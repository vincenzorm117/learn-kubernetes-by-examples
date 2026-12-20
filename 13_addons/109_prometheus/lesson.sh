# 109: Collecting metrics: Prometheus
#
# Prometheus is the usual way to collect numbers from programs over time:
# request counts, queue lengths, response times. Every so often it fetches
# each program's /metrics page (it scrapes it), stores the numbers, and
# answers queries about them in its own language, PromQL.
#
# The chart sets Prometheus up to find pods by themselves: it scrapes every
# pod with the annotation prometheus.io/scrape: "true". Here the lesson asks
# hello for its page three times, then waits until Prometheus has scraped
# the count, and queries it through Prometheus's HTTP API.
#
# Both the requests and the queries go through the API server's proxy,
# which forwards a request to a Service: .../services/NAME:PORT/proxy/PATH.
# Prometheus answers in JSON, which does not end with a new line, so each
# query runs in a separate sh together with an echo. The wait runs in a
# separate sh too, so only its first line is printed.
#
# Run: ./run 109

helm install prometheus oci://ghcr.io/prometheus-community/charts/prometheus --version 31.3.1 --values values.yaml --wait
kubectl apply -f app.yaml
kubectl rollout status deployment/hello

kubectl get --raw /api/v1/namespaces/default/services/hello:80/proxy/
kubectl get --raw /api/v1/namespaces/default/services/hello:80/proxy/
kubectl get --raw /api/v1/namespaces/default/services/hello:80/proxy/
kubectl get --raw /api/v1/namespaces/default/services/hello:80/proxy/metrics

sh -c 'for i in $(seq 40); do kubectl get --raw "/api/v1/namespaces/default/services/prometheus-server:80/proxy/api/v1/query?query=hello_requests_total" | grep -q "\"3\"" && exit; sleep 3; done; exit 1'
sh -c 'kubectl get --raw "/api/v1/namespaces/default/services/prometheus-server:80/proxy/api/v1/query?query=hello_requests_total"; echo'
sh -c 'kubectl get --raw "/api/v1/namespaces/default/services/prometheus-server:80/proxy/api/v1/query?query=count(up)"; echo'

kubectl delete -f app.yaml
helm uninstall prometheus --wait

# TRY IT: before the uninstall, run `kubectl port-forward service/prometheus-server
# 9090:80` in another terminal, open http://localhost:9090, and query
# hello_requests_total there.
