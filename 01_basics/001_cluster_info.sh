# 001: Talking to the cluster
#
# A Kubernetes cluster is a group of machines, called nodes, that run
# containers for you. You do not start containers on a node yourself.
# Instead you tell the cluster what you want, through its API server, and
# the cluster makes it happen, and keeps it that way. kubectl is the command
# that talks to the API server.
#
# kubectl reads where each cluster is, and how to log in to it, from the
# file ~/.kube/config. Each cluster there is a context, and kubectl uses the
# current one. `./cluster up` made this course's cluster, kind-k8s-learn,
# and made it the current context.
#
# Run: ./run 1

kubectl config current-context
kubectl cluster-info
kubectl version

# TRY IT: run `kubectl config get-contexts` to list every cluster kubectl
# knows about. The current one has a * in front.
