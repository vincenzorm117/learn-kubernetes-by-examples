# 041: Reaching a service from outside: NodePort
#
# A NodePort service is a ClusterIP service that also listens on one port of
# every node, and passes what arrives there on to its pods, wherever they
# run. Anything that can reach a node can then reach the service.
#
# This course's cluster passes port 30080 of your own machine to port 30080
# of the control-plane node (see cluster.yaml), so curl on your machine can
# reach the service at localhost:30080. The pods themselves run on the
# worker nodes.
#
# Each node takes a moment to start listening on a new node port, so the
# first curl tries again (--retry) until the service answers.
#
# Run: ./run 41

kubectl apply -f web.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl get service web
curl -s --retry 10 --retry-all-errors --retry-delay 1 http://localhost:30080
curl -s http://localhost:30080

kubectl delete -f .

# TRY IT: remove the nodePort line, apply, and find the port Kubernetes chose
# in `kubectl get service web`. Why can curl not reach that one?
