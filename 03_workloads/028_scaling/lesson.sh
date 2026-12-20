# 028: Scaling a Deployment
#
# `kubectl scale` changes how many replicas a Deployment keeps. New pods are
# started, or extra ones stopped, until the number is right; the template
# does not change, so no rollout happens.
#
# kubectl scale changes only the cluster, not your file, so the next apply
# of deployment.yaml sets the number back to the 3 written there. With
# manifests, the usual way is to change replicas in the file and apply it.
#
# Run: ./run 28

kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl scale deployment/web --replicas=5
kubectl rollout status deployment/web
kubectl get deployment web
kubectl scale deployment/web --replicas=1
kubectl rollout status deployment/web
kubectl get pods -l app=web
kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl get deployment web
kubectl delete -f deployment.yaml

# TRY IT: scale to 0. What is left of the Deployment and its ReplicaSet?
