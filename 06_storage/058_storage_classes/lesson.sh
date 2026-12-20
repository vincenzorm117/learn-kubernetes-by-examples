# 058: Storage classes
#
# A StorageClass says how to make volumes for claims: which provisioner
# (the program that makes them), and what to do with a volume when its claim
# is deleted. A claim names its class in storageClassName; a claim without
# one gets the class marked (default), here "standard".
#
# A claim that names a class that does not exist stays Pending, and its
# events say why. learn-fast is a class of our own, which works like
# standard.
#
# Run: ./run 58

kubectl get storageclass
kubectl apply -f class.yaml -f claims.yaml -f pod.yaml
kubectl wait --for=condition=Ready pod/user --timeout=60s
kubectl get pvc
kubectl get pv -o custom-columns=NAME:.metadata.name,CLASS:.spec.storageClassName,CLAIM:.spec.claimRef.name
kubectl describe pvc lost | tail -n 4

kubectl delete -f pod.yaml -f claims.yaml -f class.yaml

# TRY IT: run `kubectl get storageclass standard -o yaml`, and find the
# annotation that makes it the default.
