# 038: Services: one address for many pods
#
# Pods come and go, and each new pod gets a new IP address, so other
# programs should not talk to pods by IP. A Service gives a group of pods one
# stable address, its cluster IP, and spreads the connections it receives
# over the pods that its selector matches: here, the pods labelled app=web
# that the deployment in web.yaml makes.
#
# The cluster IP works only inside the cluster, so the requests come from the
# pod in client.yaml. Each answer names the pod that sent it; which pod
# answers each time is up to chance.
#
# Run: ./run 38

kubectl apply -f web.yaml -f client.yaml -f service.yaml
kubectl rollout status deployment/web
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl get service web

ip=$(kubectl get service web -o jsonpath='{.spec.clusterIP}')
kubectl exec client -- sh -c "for i in 1 2 3 4 5 6; do wget -q -O - http://$ip; done"

# kubectl expose writes the same kind of service for an existing deployment.
kubectl expose deployment web --name=web2 --port=80 --dry-run=client -o yaml

kubectl delete -f .

# TRY IT: scale the deployment to 4 pods with
# `kubectl scale deployment web --replicas=4` before the requests, and send
# more of them.
