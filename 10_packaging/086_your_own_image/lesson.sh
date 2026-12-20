# 086: Running your own image
#
# Each node has its own store of images, separate from the one `docker`
# uses on your machine, so an image you build is not yet anywhere the
# cluster can find it. Normally you push it to a registry that the nodes
# can pull from. With kind, `kind load docker-image` copies it straight
# into every node instead.
#
# The image here is a small Python web server, which answers with the name
# of the pod it runs in. Its readiness probe makes `kubectl rollout status`
# wait until the server answers. -q makes docker build print only the
# image's ID.
#
# kubectl exec and logs with deploy/hello pick one of the deployment's
# pods. The log has a line for every request, including the ones the
# readiness probe makes each second.
#
# Run: ./run 86

docker build -q -t k8s-learn-hello:1.0 .
kind load docker-image k8s-learn-hello:1.0 --name k8s-learn
kubectl apply -f deployment.yaml
kubectl rollout status deployment/hello --timeout=60s
kubectl exec deploy/hello -- wget -q -O - http://127.0.0.1:8000
kubectl logs deploy/hello
kubectl delete -f deployment.yaml

# TRY IT: change the answer in app.py, build it as k8s-learn-hello:1.1, load
# it, and switch the deployment to it with `kubectl set image
# deployment/hello hello=k8s-learn-hello:1.1`.
