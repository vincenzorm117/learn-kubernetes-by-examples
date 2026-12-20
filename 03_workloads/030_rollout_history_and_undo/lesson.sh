# 030: Rollout history and undo
#
# Each change to the pod template is a new revision, and the Deployment
# keeps the old ReplicaSets so it can go back. `kubectl rollout history`
# lists the revisions, with the change-cause annotation if there is one,
# and `kubectl rollout undo` goes back to the previous one.
#
# Here the second version is broken: its pods crash. With minReadySeconds,
# a new pod must stay ready for 5 seconds before it counts, which the
# broken ones never do. So the rollout gets stuck, and the Deployment keeps
# most of the old pods running. `kubectl rollout status` fails after its
# timeout, on purpose, and undo brings back the working version.
#
# undo changes the Deployment in the cluster, but not your file, and
# kubectl warns about that: the next apply of deployment-broken.yaml would
# bring the mistake back.
#
# Run: ./run 30

kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl apply -f deployment-broken.yaml
kubectl rollout status deployment/web --timeout=15s
kubectl get pods -l app=web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl delete -f deployment.yaml

# TRY IT: go back to a revision by number, with --to-revision.
