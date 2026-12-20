# 063: Readiness probes: only send traffic to pods that are ready
#
# A readiness probe says whether a container can take requests right now,
# for example once it has loaded its data. Until the probe passes, the pod
# is not Ready (READY shows 0/1), and Services leave it out: it is not one
# of their endpoints. A failing readiness probe never restarts anything; it
# only keeps traffic away.
#
# Here the probe fetches /ready.html, which nginx does not have, so the pod
# runs but is not ready. Once the page exists, it becomes ready, and the
# Service sends traffic to it.
#
# Run: ./run 63

kubectl apply -f web.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Running pod/web --timeout=60s
kubectl get pod web
kubectl describe service web | grep Endpoints

kubectl exec web -- touch /usr/share/nginx/html/ready.html
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web
kubectl describe service web | grep Endpoints

kubectl delete -f web.yaml

# TRY IT: before the end, delete ready.html again with kubectl exec. How
# long does the pod stay Ready?
