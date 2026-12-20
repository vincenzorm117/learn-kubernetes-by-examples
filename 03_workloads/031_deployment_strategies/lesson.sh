# 031: How a Deployment replaces pods: strategies
#
# strategy decides how a rollout swaps old pods for new ones:
#
#   RollingUpdate  a few at a time (the default). maxSurge is how many extra
#                  pods it may start, and maxUnavailable how many fewer
#                  ready pods it may have; both default to 25%.
#   Recreate       stop every old pod first, then start the new ones. There
#                  is a gap with no pods, but old and new never run at once,
#                  which some programs need.
#
# `kubectl rollout restart` starts a rollout without changing anything
# else. The Deployment's events show the steps: Recreate scales the old
# ReplicaSet to 0 in one go, while careful moves one pod at a time.
#
# Run: ./run 31

kubectl apply -f recreate.yaml -f careful.yaml
kubectl rollout status deployment/recreate
kubectl rollout status deployment/careful
kubectl rollout restart deployment/recreate deployment/careful
kubectl rollout status deployment/recreate
kubectl rollout status deployment/careful
kubectl get events --field-selector involvedObject.name=recreate,reason=ScalingReplicaSet -o custom-columns=MESSAGE:.message
kubectl get events --field-selector involvedObject.name=careful,reason=ScalingReplicaSet -o custom-columns=MESSAGE:.message
kubectl delete -f recreate.yaml -f careful.yaml

# TRY IT: set maxSurge to 3 and maxUnavailable to 0 in careful.yaml. How do
# the events change?
