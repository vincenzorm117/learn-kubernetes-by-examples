# 006: Reading a pod's output with kubectl logs
#
# Kubernetes keeps what each container writes to its output, and
# `kubectl logs` shows it. --tail shows only the last lines, and
# --timestamps adds the time of each line. -f (follow) keeps showing new
# lines, until you press Ctrl-C.
#
# Anything after -- is the command to run in the container. --restart=Never
# tells Kubernetes that the pod is done once its program ends, instead of
# starting it again (lesson 022). The second wait waits for the pod's phase
# to become Succeeded, which means the program ended with exit code 0.
#
# Run: ./run 6

kubectl run counter --image=busybox:1.38 --restart=Never -- sh -c 'for i in 1 2 3; do echo "tick $i"; sleep 1; done'
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/counter --timeout=60s
kubectl logs counter
kubectl logs counter --tail=1
kubectl logs counter --timestamps
kubectl delete pod counter

# kubectl logs nothing  # ERROR: pods "nothing" not found

# TRY IT: count to 30 instead, and in another terminal follow the output
# with `kubectl logs -f counter` while it runs.
