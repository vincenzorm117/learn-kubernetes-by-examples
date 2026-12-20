# 012: Describing a pod in a file
#
# Instead of a kubectl command for each thing, you usually describe what you
# want in a YAML file, called a manifest, and hand it to the cluster with
# `kubectl apply -f`. The file can be kept, reviewed and changed like any
# code. pod.yaml, next to this lesson, describes the same pod that
# `kubectl run web` made in lesson 004.
#
# Every manifest says which apiVersion and kind it is, has metadata such as
# the name, and a spec: what you want. `kubectl delete -f` removes what a
# file describes.
#
# Run: ./run 12

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl get pod web
kubectl delete -f pod.yaml

# TRY IT: add a second pod to the same file, after a line holding only ---,
# which separates manifests in one file. Apply and delete both together.
