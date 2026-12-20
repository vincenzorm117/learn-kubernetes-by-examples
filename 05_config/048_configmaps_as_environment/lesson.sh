# 048: ConfigMap values as environment variables
#
# A container can take its environment variables from a ConfigMap, in two
# ways. env with configMapKeyRef takes one key and gives it any name you
# like. envFrom takes every key of the ConfigMap at once, each under its own
# name.
#
# A pod that names a ConfigMap that does not exist does not start: its
# container waits with CreateContainerConfigError. That is why the ConfigMap
# is applied first here.
#
# Run: ./run 48

kubectl apply -f configmap.yaml
kubectl apply -f pod.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/show-env --timeout=60s
kubectl logs show-env

kubectl delete -f pod.yaml -f configmap.yaml

# TRY IT: add a variable that takes the key retries under the name
# MAX_RETRIES.
