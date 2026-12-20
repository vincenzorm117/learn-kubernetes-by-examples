# 057: Storage that outlives pods: PersistentVolumeClaims
#
# A PersistentVolumeClaim (PVC) asks for storage: how much, and how it will
# be used. Kubernetes answers it with a PersistentVolume (PV), a piece of
# real storage, and the data in it stays until the claim is deleted. A pod
# then mounts the claim by name.
#
# This cluster's storage class (lesson 058) makes a PV only once a pod needs
# the claim, so the claim is Pending at first. Here the data survives the
# pod being deleted and a new one taking its place.
#
# Run: ./run 57

kubectl apply -f claim.yaml
kubectl get pvc notes

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/notebook --timeout=60s
kubectl get pvc notes
kubectl get pv
kubectl exec notebook -- sh -c 'echo "buy milk" > /notes/todo.txt'

kubectl delete pod notebook
kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/notebook --timeout=60s
kubectl exec notebook -- cat /notes/todo.txt

kubectl delete -f pod.yaml -f claim.yaml

# TRY IT: after deleting the claim, run `kubectl get pv` a few times. What
# happens to the volume?
