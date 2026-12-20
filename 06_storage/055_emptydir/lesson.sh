# 055: emptyDir: a folder shared by a pod's containers
#
# A container's own files are lost when it restarts. Volumes are folders
# that live outside the containers. The simplest kind, emptyDir, starts
# empty when the pod starts, survives containers restarting, and is deleted
# with the pod. Its usual use is sharing files between the containers of one
# pod, or scratch space.
#
# -c picks the container to run a command in, as the pod has two.
#
# Run: ./run 55

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/shared --timeout=60s
kubectl exec shared -c nginx -- wget -q -O - http://localhost/
sleep 2
kubectl exec shared -c nginx -- wget -q -O - http://localhost/
kubectl exec shared -c writer -- ls -l /pages

kubectl delete -f pod.yaml

# TRY IT: add `medium: Memory` under emptyDir, so the folder is kept in
# memory, and look at it with `kubectl exec shared -c writer -- df -h /pages`.
