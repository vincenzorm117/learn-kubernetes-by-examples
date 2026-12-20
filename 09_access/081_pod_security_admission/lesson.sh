# 081: Pod Security Admission: rules for a whole namespace
#
# Instead of trusting every pod to set a good securityContext, a namespace
# can demand it. A label on the namespace picks one of three standards:
# privileged (anything goes), baseline (blocks the known dangerous
# settings) or restricted (also requires running as non-root, dropping all
# capabilities and more). The mode enforce refuses pods that break it; warn
# and audit only report them.
#
# compliant meets the restricted standard. A plain nginx pod does not, so
# it is refused, and the message lists every reason.
#
# Run: ./run 81

kubectl apply -f restricted.yaml
kubectl get namespace learn-restricted --show-labels
kubectl wait --for=condition=Ready pod/compliant -n learn-restricted --timeout=60s
kubectl get pods -n learn-restricted

# kubectl run plain -n learn-restricted --image=nginx:1.30-alpine  # ERROR: violates PodSecurity "restricted:latest"

kubectl delete -f restricted.yaml

# TRY IT: change the label's mode from enforce to warn, apply it, and run
# the plain nginx pod. Is it made this time? Then delete it.
