# 020: Init containers: steps before the main container
#
# An init container runs before the main containers, and must finish
# successfully before they start. If it fails, Kubernetes tries it again.
# Init containers are used to wait for something, or to prepare something,
# such as files or a database schema, with tools the main image does not
# have.
#
# While it runs, the pod's status is Init:0/1: none of its one init
# container has finished yet.
#
# Run: ./run 20

kubectl apply -f pod.yaml
kubectl get pod web
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web
kubectl logs web -c prepare
kubectl get pod web -o jsonpath='{.status.initContainerStatuses[0].state.terminated.reason}{"\n"}'
kubectl delete -f pod.yaml

# TRY IT: change the init container's command to `exit 1`, apply, and watch
# the status with `kubectl get pod web` a few times.
