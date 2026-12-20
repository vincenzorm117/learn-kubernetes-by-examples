# 018: Environment variables
#
# env sets environment variables in a container, a name and a value each,
# like `docker run -e`. The value is always text, so numbers and words like
# true need quotes in YAML.
#
# Kubernetes fills in $(NAME) in a value, and in command and args, from the
# variables defined before it. In the command below, the shell fills in
# "$MESSAGE" itself, when it runs.
#
# Run: ./run 18

kubectl apply -f pod.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/env-demo --timeout=60s
kubectl logs env-demo
kubectl delete -f pod.yaml

# TRY IT: add a variable COUNT with the value 3, without quotes, and apply.
# What does kubectl say?
