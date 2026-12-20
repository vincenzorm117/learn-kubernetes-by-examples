# 026: ReplicaSets: keeping a number of pods running
#
# A pod on its own is not replaced if it is deleted, or if its node fails.
# A ReplicaSet keeps a number of identical pods running: it counts the pods
# that match its selector, and makes new ones from its template, or removes
# some, until the number is right. Its pods get its name plus a random
# ending.
#
# Here one pod is deleted, and the ReplicaSet makes a new one straight away.
# You rarely make ReplicaSets yourself: Deployments (lesson 027) make them
# for you.
#
# Run: ./run 26

kubectl apply -f replicaset.yaml
kubectl wait --for=jsonpath='{.status.readyReplicas}'=3 replicaset/web --timeout=60s
kubectl get replicaset web
kubectl get pods -l app=web
kubectl delete pod $(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')
kubectl get pods -l app=web
kubectl wait --for=condition=Ready pod -l app=web --timeout=60s
kubectl delete -f replicaset.yaml

# TRY IT: start a pod by hand with the label app=web, using kubectl run
# with --labels=app=web. What does the ReplicaSet do about it?
