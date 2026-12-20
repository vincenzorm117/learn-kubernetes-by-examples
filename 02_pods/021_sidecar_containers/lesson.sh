# 021: Sidecar containers
#
# A sidecar is a helper container that runs for as long as the main
# container does, such as one that ships logs or proxies traffic. You make
# one by giving an init container restartPolicy: Always. Unlike an ordinary
# init container, it does not need to finish: once it has started, the main
# containers start next to it.
#
# A sidecar does not keep a pod alive. When the main container here
# finishes, Kubernetes stops the helper, and the pod has Succeeded. With a
# plain second container (lesson 019), the pod would keep running for as
# long as the helper did.
#
# Run: ./run 21

kubectl apply -f pod.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/job-with-sidecar --timeout=60s
kubectl logs job-with-sidecar -c main
kubectl logs job-with-sidecar -c helper | tail -n 2
kubectl delete -f pod.yaml

# TRY IT: move helper from initContainers to containers (and remove its
# restartPolicy line). Does the pod still finish?
