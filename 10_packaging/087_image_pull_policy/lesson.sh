# 087: When images are downloaded: imagePullPolicy
#
# imagePullPolicy tells the node when to download a container's image:
#
#   IfNotPresent  only if the node does not have it yet
#   Always        check the registry every time the container starts
#   Never         never; the image must already be on the node
#
# If you leave it out, Kubernetes picks Always for an image with no tag or
# the tag latest, and IfNotPresent otherwise. --dry-run=server sends a pod
# to the API server, which fills in the defaults, without creating it.
#
# A pod with Never and an image the node lacks does not start: it waits
# with the reason ErrImageNeverPull.
#
# Run: ./run 87

kubectl run check --image=busybox --dry-run=server -o jsonpath='{.spec.containers[0].imagePullPolicy}{"\n"}'
kubectl run check --image=busybox:1.38 --dry-run=server -o jsonpath='{.spec.containers[0].imagePullPolicy}{"\n"}'

docker build -q -t k8s-learn-local:1.0 .
kind load docker-image k8s-learn-local:1.0 --name k8s-learn
kubectl apply -f local.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/local --timeout=60s
kubectl logs local

kubectl apply -f never.yaml
kubectl wait --for=jsonpath='{.status.containerStatuses[0].state.waiting.reason}'=ErrImageNeverPull pod/never --timeout=60s
kubectl get pod never

kubectl delete -f local.yaml -f never.yaml

# TRY IT: why is Always a poor choice for k8s-learn-local:1.0? Change
# local.yaml to Always and see what the pod's events say.
