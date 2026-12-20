# 074: Namespaces
#
# A namespace is a separate area inside a cluster, with its own pods,
# services and so on, for example one for each team or project. Names only
# have to be unique within a namespace. Until now everything went into the
# namespace called default. -n (or --namespace) picks another one, and -A
# (--all-namespaces) lists from all of them.
#
# Kubernetes keeps its own parts in kube-system. Some kinds of things, such
# as nodes and namespaces themselves, belong to no namespace (lesson 010
# showed which). Deleting a namespace deletes everything in it.
#
# Run: ./run 74

kubectl get namespaces
kubectl create namespace learn-team
kubectl run web --image=nginx:1.30-alpine -n learn-team
kubectl run web --image=nginx:1.30-alpine
kubectl get pods
kubectl get pods -n learn-team
kubectl get pods -A --field-selector metadata.name=web

kubectl delete pod web
kubectl delete namespace learn-team

# TRY IT: list everything in kube-system with `kubectl get pods -n
# kube-system`. Which of these did lesson 002 mention?
