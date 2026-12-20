# 082: Files as the source of truth: apply and diff
#
# `kubectl apply` makes the cluster match a file: it creates what is
# missing, changes what differs, and leaves alone what already matches. So
# you can keep your files in git, edit them, and apply them again as often
# as you like. That way of working is called declarative. `kubectl create`
# only ever creates, and fails if the thing is already there.
#
# `kubectl diff` shows what apply would change, without changing anything.
# It exits with code 1 when there are differences, and 0 when there are
# none. Its output compares the deployment as it is now with how it would
# be: lines starting with - would go, and lines starting with + would come.
# bigger.yaml is deployment.yaml with 2 replicas instead of 1.
#
# Run: ./run 82

kubectl apply -f deployment.yaml
kubectl apply -f deployment.yaml

# create does not compare: the deployment is already there.
# kubectl create -f deployment.yaml  # ERROR: deployments.apps "web" already exists

kubectl diff -f bigger.yaml
kubectl apply -f bigger.yaml
kubectl rollout status deployment/web --timeout=60s
kubectl get deployment web
kubectl delete -f bigger.yaml

# TRY IT: after applying bigger.yaml, run `kubectl scale deployment web
# --replicas=4`, then `kubectl diff -f bigger.yaml`. The file and the
# cluster disagree now: which one would apply keep?
