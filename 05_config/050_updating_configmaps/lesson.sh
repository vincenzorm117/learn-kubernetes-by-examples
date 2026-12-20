# 050: Changing a ConfigMap while pods use it
#
# When a ConfigMap changes, pods that use it see the change in two
# different ways:
#
#   files from a volume    are updated in place, but only when the node
#                          next checks: anywhere from a few seconds to a
#                          minute or two
#   environment variables  never change; they are set once, when the
#                          container starts, so the pod must be replaced
#
# The lesson waits, inside the pod, until the file has the new message
# (giving up after 3 minutes), so it may take a minute or two to run.
#
# Run: ./run 50

kubectl apply -f configmap.yaml -f pod.yaml
kubectl wait --for=condition=Ready pod/reader --timeout=60s
kubectl exec reader -- sh -c 'echo "file: $(cat /config/message), variable: $MESSAGE"'

kubectl apply -f configmap-v2.yaml
kubectl exec reader -- timeout 180 sh -c 'until grep -q morning /config/message; do sleep 2; done'
kubectl exec reader -- sh -c 'echo "file: $(cat /config/message), variable: $MESSAGE"'

kubectl delete -f pod.yaml -f configmap.yaml

# TRY IT: a volume mounted with subPath never gets updates. Mount only the
# file, with mountPath: /config/message and subPath: message, and run the
# lesson again with a shorter timeout.
