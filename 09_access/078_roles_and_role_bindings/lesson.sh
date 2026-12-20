# 078: Roles and role bindings: granting permissions
#
# Kubernetes decides who may do what with RBAC (role-based access
# control). A Role lists what may be done, in one namespace: verbs, such as
# get, list, create and delete, on resources, such as pods. A RoleBinding
# gives a Role to subjects: users, groups or service accounts. Anything not
# granted is refused.
#
# Run: ./run 78

kubectl apply -f rbac.yaml
kubectl auth can-i list pods --as=system:serviceaccount:default:robot
kubectl auth can-i get pods --as=system:serviceaccount:default:robot
kubectl auth can-i delete pods --as=system:serviceaccount:default:robot
kubectl auth can-i list pods -n kube-system --as=system:serviceaccount:default:robot

# --as works for every command, so you can act as robot.
kubectl get pods --as=system:serviceaccount:default:robot
# kubectl get services --as=system:serviceaccount:default:robot  # ERROR: cannot list resource "services"

kubectl delete -f rbac.yaml

# TRY IT: add "delete" to the Role's verbs, apply it, and ask can-i again.
