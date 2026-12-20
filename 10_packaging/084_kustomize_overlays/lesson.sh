# 084: One base, several variants: overlays
#
# The usual Kustomize layout is a base folder, with what every environment
# shares, and an overlay folder for each environment, which includes the
# base and changes what that environment needs. Here dev adds a name prefix
# and a label. prod adds its own prefix and label, sets 3 replicas, and
# applies a patch: a piece of YAML holding only the fields to change.
#
# Both variants can run in the same namespace side by side, because their
# names, and their selectors, differ. -l env picks everything that has an
# env label, whatever its value.
#
# Run: ./run 84

kubectl kustomize overlays/prod
kubectl apply -k overlays/dev
kubectl apply -k overlays/prod
kubectl rollout status deployment/dev-web --timeout=60s
kubectl rollout status deployment/prod-web --timeout=60s
kubectl get deployments,services -l env
kubectl get pods -l env=prod
kubectl delete -k overlays/dev
kubectl delete -k overlays/prod

# TRY IT: add a staging overlay with 2 replicas, and apply it next to the
# other two.
