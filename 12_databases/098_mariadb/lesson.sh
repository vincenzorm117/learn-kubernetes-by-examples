# 098: MariaDB
#
# MariaDB is a popular open-source fork of MySQL, and works with the same
# clients and SQL. It runs the same way as Postgres in lesson 094: a Secret,
# a StatefulSet with a volume and a Service, and a pod to run the client in.
#
# The image sets up the database shop and the user shop from the Secret,
# and envFrom hands it every key of the Secret at once. The client logs in
# as shop, not as root: an application should only get the database it
# needs.
#
# Run: ./run 98

kubectl apply -f secret.yaml -f mariadb.yaml -f client.yaml
kubectl rollout status statefulset/mariadb --timeout=180s
kubectl wait --for=condition=Ready pod/client --timeout=60s
kubectl exec client -- timeout 60 sh -c 'until mariadb-admin ping -h mariadb --silent -u shop -p"$MARIADB_PASSWORD"; do sleep 1; done'

kubectl exec client -- sh -c 'mariadb -h mariadb -u shop -p"$MARIADB_PASSWORD" shop -e "create table items (name varchar(50), price decimal(6,2))"'
kubectl exec client -- sh -c 'mariadb -h mariadb -u shop -p"$MARIADB_PASSWORD" shop -e "insert into items values (\"tea\", 2.50), (\"cake\", 3.20)"'
kubectl exec client -- sh -c 'mariadb -h mariadb -u shop -p"$MARIADB_PASSWORD" shop -e "select * from items"'

# The user shop was only given the database shop.
# kubectl exec client -- sh -c 'mariadb -h mariadb -u shop -p"$MARIADB_PASSWORD" -e "create database other"'  # ERROR: Access denied for user 'shop'

kubectl delete -f client.yaml -f mariadb.yaml -f secret.yaml
kubectl delete pvc data-mariadb-0

# TRY IT: log in as root instead, with the root password from the Secret,
# and run `show databases`.
