# 077: Service accounts: identities for pods
#
# People use the API as users. Programs in pods use it as service accounts.
# Every namespace has one called default, which pods use unless their
# serviceAccountName names another. Kubernetes puts a token for the account
# into each of its pods, at /var/run/secrets/kubernetes.io/serviceaccount,
# which a program sends to the API server to prove who it is.
#
# A new service account may do almost nothing. `kubectl auth can-i` asks
# the API server whether something is allowed, and --as asks on behalf of
# someone else. A service account's full name is
# system:serviceaccount:<namespace>:<name>.
#
# Run: ./run 77

kubectl apply -f pod.yaml
kubectl get serviceaccounts
kubectl wait --for=condition=Ready pod/worker --timeout=60s
kubectl exec worker -- ls /var/run/secrets/kubernetes.io/serviceaccount
# The file has no newline at its end, so echo adds one.
kubectl exec worker -- sh -c 'cat /var/run/secrets/kubernetes.io/serviceaccount/namespace; echo'
kubectl auth can-i list pods --as=system:serviceaccount:default:robot
kubectl delete -f pod.yaml

# TRY IT: run `kubectl auth can-i list pods` without --as. Who are you?
# `kubectl auth whoami` tells you.
