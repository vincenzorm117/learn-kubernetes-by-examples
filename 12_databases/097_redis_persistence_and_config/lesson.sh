# 097: Redis with a config file and a volume
#
# Redis reads its settings from a file, redis.conf, which here comes from a
# ConfigMap. The settings turn on the append-only file, which records every
# change on disk, and cap the memory Redis may use. With its data on a
# volume, from a StatefulSet as in lesson 095, Redis keeps its keys when the
# pod is replaced.
#
# CONFIG GET asks the running server for a setting, which shows that the
# file was read.
#
# Run: ./run 97

kubectl apply -f secret.yaml -f config.yaml -f redis.yaml
kubectl rollout status statefulset/redis --timeout=120s

kubectl exec redis-0 -- redis-cli config get maxmemory-policy
kubectl exec redis-0 -- redis-cli config get appendonly
kubectl exec redis-0 -- redis-cli set kept 'still here'
kubectl exec redis-0 -- ls /data

kubectl delete pod redis-0
kubectl rollout status statefulset/redis --timeout=120s
kubectl exec redis-0 -- redis-cli get kept

kubectl delete -f redis.yaml -f config.yaml -f secret.yaml
kubectl delete pvc data-redis-0

# TRY IT: change maxmemory to 100mb in config.yaml and apply it while Redis
# runs. Does CONFIG GET maxmemory change? Delete the pod, and ask again.
