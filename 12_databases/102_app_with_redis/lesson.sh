# 102: An app that uses Redis
#
# Most apps use a database or cache like those in this section. Here a
# small Python web app (app.py) counts its visits in Redis. It runs as two
# replicas, and the Service picks one of them at random for each request,
# but the count is shared, because it lives in Redis rather than in either
# pod. Each answer says which pod gave it. (The count starts at 2: the wait
# loop's own request was visit 1.)
#
# The app is your own image: docker builds it, and `kind load docker-image`
# copies it into the cluster's nodes (lesson 086). The app finds Redis
# through the environment variable REDIS_HOST, set to the Service's name.
#
# Choose such names with care: for every Service, Kubernetes adds variables
# to new pods, such as REDIS_SERVICE_HOST and REDIS_PORT (here
# tcp://<address>:6379). An app that read REDIS_PORT as a port number would
# crash. Near the end, the lesson prints the ones the client pod got.
#
# Run: ./run 102

docker build -q -t k8s-learn-visits:1.0 .
kind load docker-image --name k8s-learn k8s-learn-visits:1.0

kubectl apply -f redis.yaml -f counter.yaml -f client.yaml
kubectl rollout status deployment/redis --timeout=120s
kubectl rollout status deployment/counter --timeout=120s
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl exec client -- timeout 60 sh -c 'until wget -q -O /dev/null http://counter; do sleep 1; done'

kubectl exec client -- sh -c 'for i in 1 2 3 4 5; do wget -q -O - http://counter; done'

# Without Redis the app cannot count. It answers 503 Service Unavailable,
# which wget reports as an error, and its own readiness probe still passes:
# the probe only checks the app itself, not what it depends on.
kubectl scale deployment/redis --replicas=0
kubectl wait --for=delete pod -l app=redis --timeout=60s
kubectl exec client -- wget -q -O - http://counter
kubectl get pods -l app=counter
kubectl exec client -- sh -c 'env | grep ^REDIS_ | sort'

kubectl delete -f client.yaml -f counter.yaml -f redis.yaml

# TRY IT: scale Redis back up instead of deleting everything, and fetch the
# page again. What number does the count start from, and why?
