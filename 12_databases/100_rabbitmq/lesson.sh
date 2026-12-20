# 100: RabbitMQ
#
# RabbitMQ is a message broker: one program puts messages on a queue, and
# another takes them off when it is ready, so the two need not run at the
# same time or at the same speed. The management image adds web pages and
# an HTTP API on port 15672, and rabbitmqadmin, a command that uses that API.
#
# A StatefulSet suits RabbitMQ in two ways: its messages are kept on the
# volume, and it names its data after the host name, which a StatefulSet
# keeps the same (rabbitmq-0) when the pod is replaced.
#
# Run: ./run 100

kubectl apply -f secret.yaml -f rabbitmq.yaml
kubectl rollout status statefulset/rabbitmq --timeout=180s
# As in lesson 094, wait until the Service gets through to the HTTP API.
kubectl exec rabbitmq-0 -- timeout 60 sh -c 'until rabbitmqadmin -H rabbitmq -u "$RABBITMQ_DEFAULT_USER" -p "$RABBITMQ_DEFAULT_PASS" show overview > /dev/null 2>&1; do sleep 1; done'

kubectl exec rabbitmq-0 -- sh -c 'rabbitmqadmin -H rabbitmq -u "$RABBITMQ_DEFAULT_USER" -p "$RABBITMQ_DEFAULT_PASS" declare queue --name tasks --durable true'
kubectl exec rabbitmq-0 -- sh -c 'rabbitmqadmin -H rabbitmq -u "$RABBITMQ_DEFAULT_USER" -p "$RABBITMQ_DEFAULT_PASS" publish message --routing-key tasks --payload "resize photo 1"'
kubectl exec rabbitmq-0 -- sh -c 'rabbitmqadmin -H rabbitmq -u "$RABBITMQ_DEFAULT_USER" -p "$RABBITMQ_DEFAULT_PASS" publish message --routing-key tasks --payload "resize photo 2"'
kubectl exec rabbitmq-0 -- rabbitmqctl -q list_queues name messages
kubectl exec rabbitmq-0 -- sh -c 'rabbitmqadmin -H rabbitmq -u "$RABBITMQ_DEFAULT_USER" -p "$RABBITMQ_DEFAULT_PASS" get messages --queue tasks --count 1'
kubectl exec rabbitmq-0 -- rabbitmqctl -q list_queues name messages

kubectl delete -f rabbitmq.yaml -f secret.yaml
kubectl delete pvc data-rabbitmq-0

# TRY IT: before the lesson deletes everything, run
# `kubectl port-forward service/rabbitmq 15672` in another terminal, and open
# http://localhost:15672 to log in to the management pages as app.
