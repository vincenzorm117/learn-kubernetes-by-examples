# 096: Redis
#
# Redis keeps data in memory, as keys and values, and answers very fast. It
# is the usual choice for a cache, for sessions, and for counters. Here it
# runs from a Deployment with a password from a Secret, and redis-cli, which
# comes with the image, is both the readiness probe and the client.
#
# `kubectl exec deploy/redis` runs the command in a pod of the Deployment,
# whatever its generated name is. -h redis makes redis-cli go through the
# Service, as other pods would.
#
# Run: ./run 96

kubectl apply -f secret.yaml -f redis.yaml
kubectl rollout status deployment/redis --timeout=120s
# As in lesson 094, wait until the Service gets through to Redis.
kubectl exec deploy/redis -- timeout 60 sh -c 'until redis-cli -h redis ping > /dev/null 2>&1; do sleep 1; done'

kubectl exec deploy/redis -- redis-cli -h redis set greeting hello
kubectl exec deploy/redis -- redis-cli -h redis get greeting
kubectl exec deploy/redis -- redis-cli -h redis incr visits
kubectl exec deploy/redis -- redis-cli -h redis incr visits
kubectl exec deploy/redis -- redis-cli -h redis set session:42 ada EX 60
kubectl exec deploy/redis -- redis-cli -h redis ttl session:42

# Without the password, Redis refuses to answer.
# kubectl exec deploy/redis -- env -u REDISCLI_AUTH redis-cli -h redis get greeting  # ERROR: NOAUTH Authentication required

kubectl delete -f redis.yaml -f secret.yaml

# TRY IT: run `kubectl exec -it deploy/redis -- redis-cli` for an
# interactive prompt. Try KEYS * and DEL greeting.
