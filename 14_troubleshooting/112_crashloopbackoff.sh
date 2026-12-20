# 112: CrashLoopBackOff: a program that keeps failing
#
# When a container's program exits, Kubernetes starts it again (lesson 022).
# The first restart comes at once, but if it keeps failing, Kubernetes waits
# longer before each new start: 10 seconds, then 20, 40 and so on, up to
# five minutes. While it waits, the container's waiting reason is
# CrashLoopBackOff, and RESTARTS counts the attempts. STATUS in
# `kubectl get pods` shows the last thing the node reported about the
# container, so depending on the moment, the same pod may show
# CrashLoopBackOff, Error, or even Running.
#
# The reason is usually in what the program printed before it exited. Each
# start has its own logs; --previous shows those of the start before, which
# is the one that failed. The exit code is kept in the container's
# lastState.
#
# Run: ./run 112

kubectl run crashy --image=busybox:1.38 -- sh -c 'echo "cannot read settings" >&2; exit 3'
kubectl wait --for=jsonpath='{.status.containerStatuses[0].state.waiting.reason}'=CrashLoopBackOff pod/crashy --timeout=120s
kubectl get pod crashy
kubectl logs crashy --previous
kubectl get pod crashy -o jsonpath='exit code {.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'
kubectl events --for pod/crashy --types=Warning
kubectl delete pod crashy --now

# TRY IT: run `kubectl describe pod crashy` before the delete, and find Last
# State, Reason and Exit Code in it.
