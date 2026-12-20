# 052: Using Secrets in pods
#
# Pods use Secrets just as they use ConfigMaps: as environment variables
# (secretKeyRef) or as a volume with one file per key. Inside the
# container the values are plain text again. Files are often the better
# choice, because environment variables are easy to leak: into logs, error
# reports, or child processes. defaultMode sets the files' permissions.
#
# Run: ./run 52

kubectl apply -f secret.yaml -f pod.yaml
kubectl wait --for=condition=Ready pod/app --timeout=60s
kubectl exec app -- printenv DB_USER
kubectl exec app -- ls -lL /etc/db
kubectl exec app -- sh -c 'cat /etc/db/password; echo'

kubectl delete -f pod.yaml -f secret.yaml

# TRY IT: run `kubectl exec app -- mount | grep /etc/db`. Where do the files
# live?
