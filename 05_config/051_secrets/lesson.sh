# 051: Secrets
#
# A Secret is like a ConfigMap, for passwords, keys and tokens. Kubernetes
# keeps it apart so that access to it can be limited (lesson 078), and so
# that kubectl does not show its values by accident: describe shows only
# their sizes.
#
# The values are base64-encoded, not encrypted: anyone who can read the
# Secret can decode them, as base64 -d does here. In a YAML file, stringData
# takes plain text and Kubernetes encodes it. The values have no newline at
# the end, so an echo follows each one.
#
# Run: ./run 51

kubectl create secret generic api-token --from-literal=token=s3cr3t
kubectl get secret api-token -o yaml
kubectl get secret api-token -o jsonpath='{.data.token}' | base64 -d
echo

kubectl apply -f secret.yaml
kubectl describe secret db-login
kubectl get secret db-login -o jsonpath='{.data.password}' | base64 -d
echo

kubectl delete secret api-token
kubectl delete -f secret.yaml

# TRY IT: encode a value yourself with `printf hello | base64`, and put it
# under data: in a Secret instead of stringData:.
