# 117: A web app with Redis
#
# This lesson puts earlier ones together. app.py is a small web app that
# counts its visitors in Redis; it uses only Python's standard library. The
# lesson builds its image and loads it into the cluster's nodes (lesson 086),
# then applies two files:
#
#   redis.yaml  a Redis Deployment, with a readiness probe, and a Service
#               named redis (lessons 027, 038 and 063)
#   app.yaml    a ConfigMap with the app's settings (lesson 048), the app's
#               Deployment with two replicas, probes and resources (lessons
#               023, 062 and 063), and a NodePort Service on port 30080
#               (lesson 041)
#
# The app finds Redis by the Service's name, through the cluster's DNS
# (lesson 039). Its readiness probe asks Redis for a PONG, so a replica only
# gets visitors once Redis answers. Both replicas share one count, because
# the count lives in Redis, not in the app.
#
# Run: ./run 117

docker build -q -t k8s-learn-counter:1.0 .
kind load docker-image --name k8s-learn k8s-learn-counter:1.0

kubectl apply -f redis.yaml -f app.yaml
kubectl rollout status deployment/redis --timeout=120s
kubectl rollout status deployment/counter --timeout=120s
kubectl get pods -l app=counter

curl -s http://localhost:30080/
curl -s http://localhost:30080/
curl -s http://localhost:30080/
curl -s http://localhost:30080/ready

kubectl logs deployment/counter --tail=3

kubectl delete -f app.yaml -f redis.yaml

# TRY IT: before the delete, scale Redis to 0 replicas with `kubectl scale
# deployment/redis --replicas=0`. Watch the app's pods stop being ready with
# `kubectl get pods -l app=counter`, and see what /ready says now.
