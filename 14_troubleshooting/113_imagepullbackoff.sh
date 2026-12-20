# 113: ImagePullBackOff: an image that cannot be pulled
#
# A pod whose image cannot be pulled never starts. The status shows
# ErrImagePull, and then ImagePullBackOff while the node waits before trying
# again, longer each time. The usual causes are a typo in the name or tag,
# an image that needs a login, or the registry refusing too many requests.
# The events show the registry's answer.
#
# Here the tag has a typo: alpinee. The image of a pod's container is one of
# the few things that can be changed in a pod that exists (lesson 013), so
# `kubectl set image` fixes it without making the pod again.
#
# Run: ./run 113

kubectl run typo --image=nginx:1.30-alpinee
kubectl wait --for=jsonpath='{.status.containerStatuses[0].state.waiting.reason}'=ImagePullBackOff pod/typo --timeout=120s
kubectl get pod typo
kubectl events --for pod/typo --types=Warning

kubectl set image pod/typo typo=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/typo --timeout=60s
kubectl get pod typo
kubectl delete pod typo

# TRY IT: run a pod with an image name that does not exist at all, such as
# nosuchuser/nosuchimage:1.0, and compare its events.
