# 083: Kustomize: several files as one
#
# Kustomize is built into kubectl. A folder with a kustomization.yaml in it
# describes a set of resources: which files to include, and changes to make
# to all of them, such as adding a label or choosing an image's tag. The
# files themselves stay as they are; Kustomize makes the changes on the way
# to the cluster.
#
# `kubectl kustomize` prints the result. -k (instead of -f) makes apply and
# delete work with a kustomization folder.
#
# Run: ./run 83

kubectl kustomize .
kubectl apply -k .
kubectl rollout status deployment/web --timeout=60s
kubectl get deployment,service -l course=learn
kubectl delete -k .

# TRY IT: add `namePrefix: demo-` to kustomization.yaml and print the
# result again. Which names change, and does the service still find the
# deployment's pods?
