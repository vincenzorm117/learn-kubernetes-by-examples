# 002: Nodes
#
# Nodes are the machines of the cluster. The control-plane node runs
# Kubernetes itself: the API server, the scheduler that picks a node for
# each container, and the controllers that keep things the way you asked.
# The worker nodes run your containers.
#
# kind makes each node out of a Docker container, so here all three run on
# your own machine. Kubernetes treats them like any other machines.
#
# Run: ./run 2

kubectl get nodes
kubectl get nodes -o wide
docker ps --filter name=^k8s-learn --format '{{.Names}}'
kubectl describe node k8s-learn-worker | head -n 20

# TRY IT: run `kubectl describe node k8s-learn-worker` without head, and find
# how many CPUs and how much memory the node offers (Capacity).
