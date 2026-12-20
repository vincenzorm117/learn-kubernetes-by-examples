# 014: Labels
#
# Labels are key=value pairs that you attach to anything in the cluster, to
# say what it is: which app, which part, which version. Kubernetes itself
# does nothing with them, but you and other resources use them to pick
# things out (lesson 015). pods.yaml holds three pods, separated by ---.
#
# --show-labels adds a column with every label, and -L adds a column for one
# label. `kubectl label` adds or changes a label; a key followed by - removes
# it.
#
# Run: ./run 14

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready -f pods.yaml --timeout=60s
kubectl get pods --show-labels
kubectl get pods -L app -L tier
kubectl label pod blog-web env=test
kubectl get pods -L env
kubectl label pod blog-web env-
kubectl get pods -L env

# A label that is already there is only changed with --overwrite.
# kubectl label pod blog-web app=news  # ERROR: already has a value (blog)

kubectl delete -f pods.yaml

# TRY IT: give shop-web a label version=1, then change it to 2.
