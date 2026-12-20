# 005: What happened to a pod: describe and events
#
# `kubectl describe` shows a readable summary of anything in the cluster.
# For a pod, that includes its containers, its conditions and, at the end,
# its events: the steps the cluster took, such as choosing a node, pulling
# the image and starting the container. When a pod does not start, the
# events usually say why.
#
# `kubectl events` lists events by themselves, and --for pod/web keeps only
# those about the pod named web. Kubernetes keeps events for an hour, so if
# you run the lesson twice, the list also has the events of the earlier
# pod that had the same name.
#
# Run: ./run 5

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl describe pod web
kubectl events --for pod/web
kubectl delete pod web

# TRY IT: run a pod with an image that does not exist, such as
# nginx:no-such-tag, and read its events with describe.
