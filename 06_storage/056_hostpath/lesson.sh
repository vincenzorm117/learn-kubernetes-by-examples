# 056: hostPath: a folder on the node
#
# A hostPath volume is a folder on the node the pod runs on. Unlike
# emptyDir, it stays when the pod is gone, and other pods on the same node
# can see it. But a pod on another node sees a different folder, and a pod
# with a hostPath can read and change the node's own files, so it is used
# mostly by system programs that look after nodes, not by applications.
#
# Each kind node is a Docker container, so `docker exec` can show the file
# on the node itself. The lesson removes the folder from the node at the end.
#
# Run: ./run 56

kubectl apply -f pods.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/writer pod/reader --timeout=60s
kubectl logs reader
docker exec k8s-learn-worker cat /tmp/learn-hostpath/note.txt

kubectl delete -f pods.yaml
docker exec k8s-learn-worker rm -r /tmp/learn-hostpath

# TRY IT: put the reader on k8s-learn-worker2 instead, and read its logs.
