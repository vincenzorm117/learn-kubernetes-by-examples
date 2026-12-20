# 027: Deployments
#
# A Deployment is the usual way to run a program that should keep running,
# such as a web server. Its manifest looks like a ReplicaSet's, and it makes
# a ReplicaSet to keep the pods running. What it adds is changing them
# safely: when you change the template, it makes a new ReplicaSet and moves
# over to it step by step (lesson 029).
#
# Names show the chain: the Deployment web makes the ReplicaSet web-<hash of
# the template>, which makes the pods web-<hash>-<random>.
# `kubectl rollout status` waits until the Deployment's pods are all ready.
#
# Run: ./run 27

kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl get deployments
kubectl get replicasets -l app=web
kubectl get pods -l app=web
kubectl delete -f deployment.yaml

# TRY IT: `kubectl create deployment` can make the same Deployment without a
# file. Compare its YAML (lesson 011) with deployment.yaml.
