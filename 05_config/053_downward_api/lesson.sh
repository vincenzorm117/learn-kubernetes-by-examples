# 053: Telling a pod about itself: the downward API
#
# A program sometimes needs to know where it runs: its pod's name, its IP
# address, its node, or its own memory limit. The downward API passes such
# facts in, as environment variables (fieldRef, resourceFieldRef) or as
# files in a downwardAPI volume, which suits things like labels that are
# a list.
#
# Run: ./run 53

kubectl apply -f pod.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/whoami --timeout=60s
kubectl logs whoami
kubectl get pod whoami -o wide

kubectl delete -f pod.yaml

# TRY IT: add metadata.uid as POD_UID, and print it too.
