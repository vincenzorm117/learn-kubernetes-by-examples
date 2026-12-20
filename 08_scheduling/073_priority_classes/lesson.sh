# 073: Priority and preemption
#
# A PriorityClass gives pods a priority, a number: the higher, the more
# important. Pending pods with a higher priority are scheduled first. When
# there is no room for one, the scheduler may preempt, that is evict, pods
# of lower priority to make room. PriorityClasses belong to no namespace.
#
# Both pods must run on k8s-learn-worker2, and each asks for 60% of its CPU
# (requests, lesson 023), so only one fits. The lesson reads the node's
# CPU count and writes the amount into the files with sed. low starts
# first. high then preempts it: low is stopped and deleted, and high takes
# its place.
#
# Run: ./run 73

kubectl apply -f classes.yaml
kubectl get priorityclasses

cpus=$(kubectl get node k8s-learn-worker2 -o jsonpath='{.status.allocatable.cpu}')
sed "s/CPU_REQUEST/$((cpus * 600))m/" low.yaml | kubectl apply -f -
kubectl wait --for=condition=Ready pod/low --timeout=60s

sed "s/CPU_REQUEST/$((cpus * 600))m/" high.yaml | kubectl apply -f -
kubectl wait --for=condition=Ready pod/high --timeout=60s
kubectl wait --for=delete pod/low --timeout=60s
kubectl get pods -o custom-columns=NAME:.metadata.name,PRIORITY:.spec.priority,PHASE:.status.phase
kubectl get events --field-selector reason=Preempted

kubectl delete pod high
kubectl delete -f classes.yaml

# TRY IT: give high the class learn-low too. What happens to it now?
