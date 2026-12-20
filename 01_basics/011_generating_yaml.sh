# 011: Letting kubectl write the YAML
#
# Behind every kubectl command is a description of the resource, which
# kubectl sends to the API server. Usually you write these descriptions
# yourself, as YAML files; section 2 starts with that. --dry-run=client
# -o yaml prints the description that a command would send, without sending
# it, which gives you a starting point for your own file.
#
# Run: ./run 11

kubectl run web --image=nginx:1.30-alpine --dry-run=client -o yaml
kubectl create deployment web --image=nginx:1.30-alpine --replicas=2 --dry-run=client -o yaml

# Nothing was made.
kubectl get pods

# TRY IT: print the YAML for a one-off busybox pod with --restart=Never and a
# command after --. Where does the command end up?
