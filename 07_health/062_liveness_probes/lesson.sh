# 062: Liveness probes: restarting a stuck container
#
# A program can keep running and yet stop working, for example when it is
# stuck. A liveness probe is a check that the kubelet (the part of
# Kubernetes on each node that runs the containers) repeats while the
# container runs. When it fails failureThreshold times in a row, the kubelet
# restarts the container.
#
# A probe can run a command in the container (exec, healthy when it exits
# with 0), fetch a page (httpGet, healthy for codes 200-399), or just
# connect to a port (tcpSocket). Here the program deletes the file that the
# probe reads, so it is soon restarted, and RESTARTS goes up.
#
# Run: ./run 62

kubectl apply -f pod.yaml
kubectl wait --for=jsonpath='{.status.containerStatuses[0].restartCount}'=1 pod/flaky --timeout=60s
kubectl get pod flaky
kubectl get events --field-selector involvedObject.name=flaky,reason=Unhealthy
kubectl delete -f pod.yaml

# TRY IT: change the probe to check /tmp, which always exists, and watch the
# pod for a minute with `kubectl get pod flaky -w`. Does it still restart?
