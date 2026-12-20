# 059: Volumes made by hand
#
# Before storage classes, an administrator made PersistentVolumes by hand,
# and claims took whichever fitted. That still works, for storage that
# already exists. The claim here asks for the volume by name.
#
# A claim and its volume are bound to each other, one to one. When the claim
# is deleted, a volume with the Retain policy keeps its data and becomes
# Released: no other claim can have it until someone deletes or cleans it.
# PersistentVolumes belong to no namespace, which is why this one has a name
# starting with learn-.
#
# Run: ./run 59

kubectl apply -f volume.yaml
kubectl get pv learn-static
kubectl apply -f claim.yaml -f pod.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/writer --timeout=60s
kubectl get pv learn-static
kubectl get pvc static

kubectl delete -f pod.yaml -f claim.yaml
kubectl get pv learn-static
docker exec k8s-learn-worker cat /tmp/learn-static/kept.txt

kubectl delete -f volume.yaml
docker exec k8s-learn-worker rm -r /tmp/learn-static

# TRY IT: ask for 100Mi in claim.yaml. Why does the claim stay Pending?
