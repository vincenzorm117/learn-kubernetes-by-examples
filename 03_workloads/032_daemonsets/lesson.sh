# 032: DaemonSets: one pod on every node
#
# A DaemonSet runs one copy of a pod on each node, and adds one when a node
# joins. It is used for programs that look after the node itself, such as
# log collectors and monitoring agents. kube-proxy and kindnet, in the
# kube-system namespace, are DaemonSets too.
#
# There is no replicas: the nodes decide how many. Here there are two pods,
# not three, because the control-plane node has a taint that keeps ordinary
# pods away (lesson 071).
#
# The NODE variable comes from the pod's own details (lesson 053 has more).
#
# Run: ./run 32

kubectl apply -f daemonset.yaml
kubectl rollout status daemonset/node-agent
kubectl get daemonset node-agent
kubectl get pods -l app=node-agent -o wide
kubectl logs -l app=node-agent
kubectl get daemonsets -n kube-system
kubectl delete -f daemonset.yaml

# TRY IT: the DaemonSets in kube-system do run on the control-plane node.
# Find out why with `kubectl get daemonset kube-proxy -n kube-system -o yaml`
# (look for tolerations).
