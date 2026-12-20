# 079: Cluster roles: permissions across the whole cluster
#
# A ClusterRole is a Role that belongs to no namespace. Given with a
# ClusterRoleBinding, it applies in every namespace, and it can also cover
# things outside namespaces, such as nodes. Given with a RoleBinding, it
# applies only in that binding's namespace, which lets one ClusterRole be
# reused in many namespaces. Kubernetes has ready-made ones, such as view,
# edit and admin.
#
# When asked about nodes, can-i adds a warning that nodes belong to no
# namespace. It is only a note: the answer comes after it.
#
# Run: ./run 79

kubectl apply -f rbac.yaml
kubectl get clusterroles view edit admin
kubectl auth can-i list nodes --as=system:serviceaccount:default:robot
kubectl auth can-i list services --as=system:serviceaccount:default:robot
kubectl auth can-i list services -n kube-system --as=system:serviceaccount:default:robot
kubectl auth can-i delete services --as=system:serviceaccount:default:robot
kubectl delete -f rbac.yaml

# TRY IT: run `kubectl describe clusterrole view` to see what view allows.
