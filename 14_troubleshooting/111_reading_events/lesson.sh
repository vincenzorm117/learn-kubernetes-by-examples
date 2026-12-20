# 111: Reading events
#
# When something does not work, start with the events. The parts of the
# cluster write an event whenever they do something, or fail to: the
# scheduler when it places a pod, the node when it pulls an image or cannot
# mount a volume. Events are kept for an hour.
#
# `kubectl events` lists them, oldest first. --for keeps only those about one
# thing, and --types=Warning only the ones that report a problem. --for goes
# by name, so it also shows the events of an earlier pod with the same name,
# if that was in the last hour.
#
# Here the pod needs a ConfigMap that does not exist, so its container
# cannot start, and it stays in ContainerCreating. Nothing about that is an
# error in `kubectl get pods`; the events say why. The sleep gives the node
# time to try. Making the ConfigMap fixes it, and the node retries by itself.
#
# Run: ./run 111

kubectl apply -f pod.yaml
sleep 5
kubectl get pod needs-settings
kubectl events --for pod/needs-settings --types=Warning

kubectl create configmap settings --from-literal=mode=demo
kubectl wait --for=condition=Ready pod/needs-settings --timeout=120s
kubectl events --for pod/needs-settings

kubectl delete -f pod.yaml
kubectl delete configmap settings

# TRY IT: run `kubectl events -A --types=Warning` to see the warnings in
# every namespace of the cluster.
