# 094: PostgreSQL
#
# Postgres is the most widely used open-source relational database, and the
# official postgres image runs it. The usual way to run it in Kubernetes:
#
#   secret.yaml    the password, kept apart from everything else
#   postgres.yaml  a StatefulSet with one pod, postgres-0, whose data lives
#                  on its own volume (lesson 060), and a Service named
#                  postgres in front of it
#   client.yaml    a pod with the psql client, to try it out
#
# The readiness probe runs pg_isready, Postgres's own check, so the pod is
# Ready only once the server takes connections (postgres.yaml explains its
# -h 127.0.0.1). The client finds the server by the Service's name, and
# logs in with the password from the Secret.
#
# A pod turning Ready and the Service sending it traffic are a moment apart,
# so clients should wait for the database themselves, as the client does
# here with pg_isready in a loop, giving up after 60 seconds (timeout 60).
#
# Run: ./run 94

kubectl apply -f secret.yaml -f postgres.yaml -f client.yaml
kubectl rollout status statefulset/postgres --timeout=120s
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl exec client -- timeout 60 sh -c 'until pg_isready -q; do sleep 1; done'

kubectl exec client -- psql -c 'select version()'
kubectl exec client -- psql -c 'create table notes (id serial primary key, text text)'
kubectl exec client -- psql -c "insert into notes (text) values ('first'), ('second')"
kubectl exec client -- psql -c 'select * from notes'

# The wrong password is refused.
# kubectl exec client -- env PGPASSWORD=wrong psql -c 'select 1'  # ERROR: password authentication failed for user "postgres"

kubectl get pvc

# Deleting a StatefulSet keeps its volume claims, so the data is not lost
# by accident. Here the claim is deleted too.
kubectl delete -f client.yaml -f postgres.yaml -f secret.yaml
kubectl delete pvc data-postgres-0

# TRY IT: run `kubectl exec -it client -- psql` in your terminal for an
# interactive prompt, before the lesson deletes everything. \dt lists the
# tables, and \q quits.
