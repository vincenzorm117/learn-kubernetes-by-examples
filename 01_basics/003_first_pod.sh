# 003: Your first pod
#
# The smallest thing Kubernetes runs is a pod: one or more containers that
# run together on one node. `kubectl run` makes a pod with one container,
# here the nginx web server. The scheduler picks a node for it, and that
# node downloads the image, if it does not have it yet, and starts the
# container. All of that takes a moment, so straight after `kubectl run` the
# pod may still be getting ready.
#
# -o wide adds the pod's own IP address and the node it runs on.
#
# Run: ./run 3

kubectl run hello --image=nginx:1.30-alpine
kubectl get pods
kubectl get pod hello -o wide

# A name can only be used by one pod at a time.
# kubectl run hello --image=nginx:1.30-alpine  # ERROR: pods "hello" already exists

kubectl delete pod hello

# TRY IT: run the lesson a few times. Does the pod always land on the same
# node?
