# 101: Memcached
#
# Memcached is a simple, fast cache that only lives in memory. Its protocol
# is plain text, so any tool that can open a network connection can use it.
# Here busybox's nc sends commands through the Service:
#
#   set greeting 0 60 5   store 5 bytes under greeting, for 60 seconds
#   get greeting          fetch it
#   quit                  close the connection
#
# Each line ends with \r\n, as the protocol requires. The readiness probe is
# a tcpSocket probe: ready as soon as the port takes connections.
#
# Run: ./run 101

kubectl apply -f memcached.yaml -f client.yaml
kubectl rollout status deployment/memcached --timeout=120s
kubectl wait --for=condition=Ready pod/client --timeout=60s
# As in lesson 094, wait until the Service gets through to Memcached.
kubectl exec client -- timeout 60 sh -c 'until nc -z memcached 11211; do sleep 1; done'

kubectl exec client -- sh -c 'printf "set greeting 0 60 5\r\nhello\r\nget greeting\r\nquit\r\n" | nc memcached 11211'
kubectl exec client -- sh -c 'printf "stats\r\nquit\r\n" | nc memcached 11211 | grep -E "curr_items|limit_maxbytes"'

kubectl delete -f client.yaml -f memcached.yaml

# TRY IT: store a value for 2 seconds, wait 3 seconds, and get it again.
