# 016: Annotations
#
# Annotations are key=value pairs too, but they are not for picking things
# out: there are no selectors for them. They hold extra information, such as
# a description, a contact, or settings that some tool reads. Their values
# can be long and contain any text.
#
# `kubectl annotate` adds one, much like `kubectl label`.
#
# Run: ./run 16

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web -o jsonpath='{.metadata.annotations.description}{"\n"}'
kubectl annotate pod web reviewed-by=Ada
kubectl describe pod web | grep -A 3 '^Annotations:'
kubectl delete -f pod.yaml

# TRY IT: kubectl adds an annotation of its own when you apply a file. Look
# at all the annotations with -o yaml, before the pod is deleted.
