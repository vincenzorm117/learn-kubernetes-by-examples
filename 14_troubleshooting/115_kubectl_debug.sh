# 115: Debugging a running pod with kubectl debug
#
# Many images hold only their program, with no shell or tools, so
# `kubectl exec` has nothing to run. `kubectl debug` adds an ephemeral
# container to a running pod instead: a temporary extra container, from
# whatever image you choose, that shares the pod's network. With --target it
# also sees the processes of that container. It does not restart the pod.
#
# Without -it, the debug container runs its command and stops, and its
# output is read with `kubectl logs -c` and the name given by --container.
# An ephemeral container cannot be removed again; it goes with the pod.
#
# Run: ./run 115

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s

kubectl debug web --image=busybox:1.38 --target=web --container=debugger -- ps
kubectl wait --for=jsonpath='{.status.ephemeralContainerStatuses[0].state.terminated.reason}'=Completed pod/web --timeout=60s
kubectl logs web -c debugger
kubectl get pod web -o jsonpath='{.spec.ephemeralContainers[0].name}{"\n"}'

kubectl delete pod web

# TRY IT: run `kubectl debug -it web --image=busybox:1.38 --target=web -- sh`
# in your terminal, and look around: ps, and wget -q -O - localhost.
