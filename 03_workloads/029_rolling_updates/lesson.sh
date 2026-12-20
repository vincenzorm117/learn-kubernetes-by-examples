# 029: Rolling updates
#
# Changing anything in a Deployment's pod template, such as the image or an
# environment variable, starts a rollout. The Deployment makes a new
# ReplicaSet for the new template and replaces the pods step by step: it
# starts some new ones, and stops old ones as the new ones become ready, so
# the program keeps serving all the time. The old ReplicaSet stays, scaled
# to 0, in case you want to go back (lesson 030).
#
# deployment-v2.yaml differs from deployment.yaml only in VERSION. Changing
# the image tag, for a new version of a program, is the more common change,
# and works the same way.
#
# Run: ./run 29

kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
kubectl get replicasets -l app=web
kubectl apply -f deployment-v2.yaml
kubectl rollout status deployment/web
kubectl get replicasets -l app=web
kubectl delete -f deployment.yaml

# TRY IT: run `kubectl set image deployment/web web=busybox:1.38` after the
# update, and look at the pods. What goes wrong, and why does the
# Deployment keep some old pods running?
