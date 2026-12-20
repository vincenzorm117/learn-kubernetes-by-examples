# 007: Running a command inside a pod
#
# `kubectl exec` runs a command in a container of a running pod, next to its
# main program, as `docker exec` does. Everything after -- is the command.
#
# Run: ./run 7

kubectl run web --image=nginx:1.30-alpine
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl exec web -- ls /usr/share/nginx/html
kubectl exec web -- hostname
kubectl exec web -- sh -c 'echo "<h1>changed</h1>" > /usr/share/nginx/html/index.html'
kubectl exec web -- cat /usr/share/nginx/html/index.html
kubectl delete pod web

# TRY IT: before the pod is deleted, run `kubectl exec -it web -- sh` in your
# terminal for a shell inside it. Type exit to leave.
