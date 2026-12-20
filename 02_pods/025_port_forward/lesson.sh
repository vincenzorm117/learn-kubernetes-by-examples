# 025: Reaching a pod from your machine: port-forward
#
# Pod IP addresses only work inside the cluster. `kubectl port-forward`
# passes connections from a port on your machine to a port of a pod,
# through the API server, for as long as it runs. It is meant for trying
# things and debugging, not for real traffic.
#
# Here it runs in the background (&), so that curl can use it. curl tries
# again until the forward is ready, and kill stops the forward at the end.
# port-forward prints a line for every connection it handles, and the
# shell says so when kill has stopped it (Terminated).
#
# Run: ./run 25

kubectl apply -f pod.yaml
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl port-forward pod/web 8080:80 &
curl -s --retry 10 --retry-connrefused --retry-delay 1 http://localhost:8080 | head -n 4
kill $!
kubectl delete -f pod.yaml

# TRY IT: run `kubectl port-forward pod/web 8080:80` yourself, before the
# pod is deleted, and open http://localhost:8080 in your browser. Press
# Ctrl-C to stop it.
