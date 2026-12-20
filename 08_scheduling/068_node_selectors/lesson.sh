# 068: Choosing nodes with labels and nodeSelector
#
# Nodes have labels too, like pods (lesson 014). Kubernetes sets some of
# them, such as kubernetes.io/hostname, and you can add your own with
# `kubectl label node`. A pod's nodeSelector lists labels that a node must
# have before the scheduler will put the pod there.
#
# fast asks for disk=ssd, which only k8s-learn-worker2 has. faster asks for
# disk=nvme, which no node has, so it stays Pending, and its PodScheduled
# condition says why. A label key followed by - removes the label again.
#
# Run: ./run 68

kubectl label node k8s-learn-worker2 disk=ssd
kubectl get nodes -L disk
kubectl apply -f pods.yaml
kubectl wait --for=condition=Ready pod/fast --timeout=60s
kubectl wait --for=condition=PodScheduled=False pod/faster --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,NODE:.spec.nodeName
kubectl get pod faster -o jsonpath='{.status.conditions[0].message}{"\n"}'

kubectl delete -f pods.yaml
kubectl label node k8s-learn-worker2 disk-

# TRY IT: while faster is Pending, label k8s-learn-worker with disk=nvme.
# What happens to faster? Remove the label afterwards.
