# 118: The app in development and production, with Kustomize
#
# The app from lesson 117 again, now as one base and two overlays
# (lessons 083 to 085):
#
#   base/            Redis, the app and its Service, and a generated
#                    ConfigMap with the app's settings
#   overlays/dev/    the namespace learn-dev, and a greeting of its own
#   overlays/prod/   the namespace learn-prod, three replicas, a greeting of
#                    its own, and resource requests and limits, added with a
#                    patch
#
# Each overlay changes only what differs, so both copies run side by side
# in their own namespaces, each with its own Redis. The ConfigMap's name
# gets a hash of its contents, and Kustomize updates the Deployment to match.
#
# Run: ./run 118

docker build -q -t k8s-learn-counter:1.0 ../117_web_app_with_redis
kind load docker-image --name k8s-learn k8s-learn-counter:1.0

kubectl kustomize overlays/prod | grep -E 'namespace:|replicas:|GREETING|name: counter-'

kubectl apply -k overlays/dev
kubectl apply -k overlays/prod
kubectl rollout status -n learn-dev deployment/counter --timeout=120s
kubectl rollout status -n learn-prod deployment/counter --timeout=120s
kubectl get deployments -n learn-dev
kubectl get deployments -n learn-prod

kubectl exec -n learn-dev deployment/counter -- wget -q -O - http://counter
kubectl exec -n learn-prod deployment/counter -- wget -q -O - http://counter

kubectl delete -k overlays/dev
kubectl delete -k overlays/prod

# TRY IT: add a staging overlay with two replicas and its own namespace,
# learn-staging, and apply it next to the other two.
