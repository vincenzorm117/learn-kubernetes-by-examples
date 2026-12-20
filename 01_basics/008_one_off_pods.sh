# 008: One-off pods
#
# With --rm and -i, `kubectl run` works like `docker run --rm -i`: it waits
# for the program, shows its output, and deletes the pod at the end. -q
# (quiet) leaves out kubectl's own messages. Such a pod is handy for trying
# something from inside the cluster, such as fetching a page from another
# pod by its IP address.
#
# kubectl connects to the program only once it has started. A program that
# ends straight away can finish before that, and then kubectl warns and
# shows the output twice. The `sleep 1` gives it time to connect.
#
# Run: ./run 8

kubectl run hello --image=busybox:1.38 --rm -i -q --restart=Never -- sh -c 'sleep 1; echo hello from inside the cluster'

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s
ip=$(kubectl get pod web -o jsonpath='{.status.podIP}')
kubectl run fetch --image=busybox:1.38 --rm -i -q --restart=Never -- sh -c "sleep 1; wget -q -O - http://$ip | head -n 4"
kubectl delete pod web

# TRY IT: send text into a one-off pod: echo hi | kubectl run upper
# --image=busybox:1.38 --rm -i -q --restart=Never -- tr a-z A-Z
