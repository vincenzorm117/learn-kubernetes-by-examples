# 013: Changing a pod by applying again
#
# `kubectl apply` compares the file with what is in the cluster, and changes
# only what differs: it says created, configured (changed) or unchanged.
# That is why you apply the same file again after editing it, instead of
# deleting and creating.
#
# A running pod can only change a little, though: its labels and
# annotations, and a container's image. Most of its spec, such as a
# container's environment, is fixed once the pod exists. To change those, you
# make a new pod; section 3 shows how Deployments do that for you.
#
# Run: ./run 13

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl apply -f pod.yaml
kubectl apply -f pod-labelled.yaml
kubectl get pod web --show-labels

# kubectl apply -f pod-env.yaml  # ERROR: Forbidden: pod updates may not change fields other than

kubectl delete -f pod.yaml

# TRY IT: change the image in pod.yaml to busybox:1.38 and apply it. The
# pod is changed, but what happens to the container? Look at RESTARTS.
