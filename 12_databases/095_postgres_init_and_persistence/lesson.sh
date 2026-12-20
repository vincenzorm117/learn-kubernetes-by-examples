# 095: Setting up a database, and keeping its data
#
# The postgres image runs the .sql files in /docker-entrypoint-initdb.d the
# first time it starts, while the data folder is still empty. Here a
# ConfigMap (lesson 049) puts a schema there, so the table visits exists
# from the start. The setup only ever runs once: on later starts the data
# folder is not empty, and the scripts are skipped.
#
# The data lives on the volume claim data-postgres-0, not in the pod. When
# the pod is deleted, the StatefulSet makes a new postgres-0, which gets the
# same claim, and so finds the same rows: the one schema.sql added, and the
# one the lesson added.
#
# Run: ./run 95

kubectl apply -f secret.yaml -f init.yaml -f postgres.yaml -f client.yaml
kubectl rollout status statefulset/postgres --timeout=120s
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl exec client -- timeout 60 sh -c 'until pg_isready -q; do sleep 1; done'

kubectl exec client -- psql -c 'insert into visits default values'
kubectl exec client -- psql -c 'select count(*) from visits'

kubectl delete pod postgres-0
kubectl rollout status statefulset/postgres --timeout=120s
kubectl exec client -- timeout 60 sh -c 'until pg_isready -q; do sleep 1; done'
kubectl exec client -- psql -c 'select count(*) from visits'

kubectl delete -f client.yaml -f postgres.yaml -f init.yaml -f secret.yaml
kubectl delete pvc data-postgres-0

# TRY IT: add a second insert to schema.sql and delete only the pod again.
# Does the new row appear? What would you have to delete for it to appear?
