# 046: Network policies: who may connect to whom
#
# By default every pod can connect to every other pod. A NetworkPolicy
# limits that: once a policy selects some pods, they accept only the
# connections that a policy allows, and everything else is dropped. The
# policy in policy.yaml lets only pods labelled role=frontend reach the web
# pods.
#
# The cluster's network plugin is what enforces policies. kind's plugin,
# kindnet, does; on a cluster whose plugin does not, policies are accepted
# but change nothing.
#
# The stranger's last request fails on purpose: with no answer, wget gives up
# after 3 seconds (-T 3).
#
# Run: ./run 46

kubectl apply -f web.yaml -f service.yaml -f clients.yaml
kubectl rollout status deployment/web
kubectl wait --for=condition=Ready pod/frontend pod/stranger --timeout=60s

kubectl exec frontend -- wget -q -T 3 -O - http://web
kubectl exec stranger -- wget -q -T 3 -O - http://web

kubectl apply -f policy.yaml
kubectl get networkpolicy
kubectl exec frontend -- wget -q -T 3 -O - http://web
kubectl exec stranger -- wget -q -T 3 -O - http://web

kubectl delete -f .

# TRY IT: add the label to the stranger with
# `kubectl label pod stranger role=frontend`, and try its request again.
