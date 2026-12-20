# 099: MongoDB
#
# MongoDB stores documents, JSON-like records, instead of rows in tables.
# It runs like the other databases: a Secret with the administrator's
# name and password, a StatefulSet with a volume for /data/db, and a
# Service. mongosh, its shell, comes with the image; here it runs inside the
# mongo pod, but connects through the Service, as an application would.
#
# A connection string holds everything needed to connect: the user, the
# password, the host, the database and options. authSource=admin says that
# the user was made in the admin database.
#
# Run: ./run 99

kubectl apply -f secret.yaml -f mongo.yaml
kubectl rollout status statefulset/mongo --timeout=180s
# As in lesson 094, wait until the Service gets through to MongoDB.
kubectl exec mongo-0 -- timeout 60 sh -c 'until mongosh --quiet mongodb://mongo --eval 1 > /dev/null 2>&1; do sleep 1; done'

kubectl exec mongo-0 -- sh -c 'mongosh --quiet "mongodb://$MONGO_INITDB_ROOT_USERNAME:$MONGO_INITDB_ROOT_PASSWORD@mongo/shop?authSource=admin" --eval "db.items.insertMany([{ name: \"tea\", price: 2.5 }, { name: \"cake\", price: 3.2 }]); db.items.countDocuments()"'
kubectl exec mongo-0 -- sh -c 'mongosh --quiet "mongodb://$MONGO_INITDB_ROOT_USERNAME:$MONGO_INITDB_ROOT_PASSWORD@mongo/shop?authSource=admin" --eval "db.items.find({ price: { \$lt: 3 } }, { _id: 0 }).toArray()"'

# Without logging in, MongoDB refuses to read the data.
# kubectl exec mongo-0 -- mongosh --quiet mongodb://mongo/shop --eval 'db.items.countDocuments()'  # ERROR: requires authentication

kubectl delete -f mongo.yaml -f secret.yaml
kubectl delete pvc data-mongo-0

# TRY IT: run `kubectl exec -it mongo-0 -- mongosh -u admin -p change-me`
# for an interactive shell. Try `show dbs`, `use shop` and `db.items.find()`.
