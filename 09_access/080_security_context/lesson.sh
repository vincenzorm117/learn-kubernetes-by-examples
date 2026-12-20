# 080: Security context: running containers with fewer powers
#
# A securityContext tightens how a container runs: as which user and group
# (runAsUser, runAsGroup), whether its own files are read-only
# (readOnlyRootFilesystem), whether it may gain more powers
# (allowPrivilegeEscalation), and which Linux capabilities it keeps. Set on
# the pod, it applies to every container; set on a container, only to it.
#
# locked-down runs as user 1000, cannot write to its own files, but can
# write to its volume. rootless-nginx demands runAsNonRoot, but the nginx
# image runs as root, so the kubelet refuses to start the container, and
# the pod's status says CreateContainerConfigError.
#
# Run: ./run 80

kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/locked-down --timeout=60s
kubectl exec locked-down -- id
kubectl exec locked-down -- touch /scratch/file
kubectl exec locked-down -- ls -l /scratch

# kubectl exec locked-down -- touch /file  # ERROR: Read-only file system

kubectl wait --for=jsonpath='{.status.containerStatuses[0].state.waiting.reason}'=CreateContainerConfigError pod/rootless-nginx --timeout=60s
kubectl get pod rootless-nginx
kubectl get pod rootless-nginx -o jsonpath='{.status.containerStatuses[0].state.waiting.message}{"\n"}'

kubectl delete -f pods.yaml

# TRY IT: add runAsUser: 101 (the nginx user) to rootless-nginx. Does the
# container start now? If it stops again, read its logs to find out why.
