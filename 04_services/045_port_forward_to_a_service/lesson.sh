# 045: Reaching a service from your machine with port-forward
#
# `kubectl port-forward` connects a port on your own machine to a service
# (or a pod, lesson 025), through the API server, for as long as it runs. It
# needs no NodePort, which makes it the usual way to look at something
# inside the cluster from your own machine. Given a service, it picks one of
# the service's pods and sends everything to that pod, so both answers below
# come from the same pod.
#
# port-forward runs until it is stopped, so the lesson starts it in the
# background with &, and stops it at the end with kill. $! is the process
# ID of the last command started with &. curl tries again until
# port-forward is listening.
#
# Run: ./run 45

kubectl apply -f web.yaml -f service.yaml
kubectl rollout status deployment/web

kubectl port-forward service/web 8080:80 &
forward=$!
curl -s --retry 10 --retry-connrefused --retry-delay 1 http://localhost:8080
curl -s http://localhost:8080
kill -INT $forward

kubectl delete -f .

# TRY IT: run `kubectl port-forward service/web 8080:80` in one terminal, and
# open http://localhost:8080 in your browser. Press Ctrl-C to stop it.
