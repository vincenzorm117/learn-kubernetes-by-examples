# 061: What happens to the data: reclaim policies
#
# A volume's reclaim policy decides what happens when its claim is deleted.
# Delete, the default for storage classes, deletes the volume and its data.
# Retain keeps both: the volume becomes Released, and the data waits for a
# person to recover it or throw it away. Retain suits data you cannot afford
# to lose by deleting the wrong claim.
#
# With Retain, nothing cleans up by itself, so this lesson finds the folder
# that holds the volume's data on its node, and deletes the volume and the
# folder itself at the end.
#
# Run: ./run 61

kubectl apply -f class.yaml -f claim.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/writer --timeout=60s
node=$(kubectl get pod writer -o jsonpath='{.spec.nodeName}')
volume=$(kubectl get pvc precious -o jsonpath='{.spec.volumeName}')
folder=$(kubectl get pv "$volume" -o jsonpath='{.spec.hostPath.path}')

kubectl delete -f claim.yaml
kubectl get pv "$volume"
docker exec "$node" cat "$folder/precious.txt"

kubectl delete pv "$volume"
docker exec "$node" rm -r "$folder"
kubectl delete -f class.yaml

# TRY IT: change the policy of an existing volume with
# kubectl patch pv NAME -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
