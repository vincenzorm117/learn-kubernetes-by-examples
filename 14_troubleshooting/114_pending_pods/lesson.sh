# 114: Pending: a pod that finds no node
#
# A pod stays Pending until the scheduler finds a node for it. If no node
# fits, the scheduler writes a FailedScheduling event that counts the nodes
# and gives each one's reason, such as too little CPU or memory left to
# promise (lesson 023), a node selector that matches no node (lesson 068),
# or a taint the pod does not tolerate (lesson 071). The control-plane node
# always counts as one with a taint.
#
# Pending is not final: the scheduler tries again whenever something
# changes. Labelling a node disktype=ssd lets picky run straight away.
#
# Run: ./run 114

kubectl apply -f greedy.yaml -f picky.yaml
kubectl wait --for=jsonpath='{.status.conditions[?(@.type=="PodScheduled")].reason}'=Unschedulable pod/greedy pod/picky --timeout=60s
kubectl get pods greedy picky
kubectl events --for pod/greedy --types=Warning
kubectl events --for pod/picky --types=Warning

kubectl label node k8s-learn-worker disktype=ssd
kubectl wait --for=condition=Ready pod/picky --timeout=60s
kubectl get pod picky -o wide

kubectl delete -f greedy.yaml -f picky.yaml
kubectl label node k8s-learn-worker disktype-

# TRY IT: change greedy's request to 100m (a tenth of a CPU) and apply it
# again. Why is the change refused? Delete the pod and apply it then.
