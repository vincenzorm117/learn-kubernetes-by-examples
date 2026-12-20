# Worked answers for quiz 12: Databases, caches and queues
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Write a Secret named db with one key, password, whose value is s3cret.
# (Lesson 094)
db_secret_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: db
stringData:
  password: s3cret
EOF
}

# 2. Write a Deployment named cache with one replica of redis:8.12-alpine.
# Its pods have the label app=cache, and a readiness probe that runs
# `redis-cli ping`. (Lesson 096)
cache_deployment_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
        - name: redis
          image: redis:8.12-alpine
          readinessProbe:
            exec:
              command: ["redis-cli", "ping"]
EOF
}

# 3. The Deployment cache runs Redis, with pods labelled app=cache. Write a
# Service named cache that sends port 6379 to it. (Lesson 096)
cache_service_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: cache
spec:
  selector:
    app: cache
  ports:
    - port: 6379
EOF
}

# 4. The Deployment cache runs Redis, without a password. Set the key color
# to blue, then print the key's value. (Lesson 096)
set_and_get_color() {
    kubectl exec deploy/cache -- redis-cli set color blue
    kubectl exec deploy/cache -- redis-cli get color
}

# 5. Write a ConfigMap named cache-config with a key redis.conf that sets
# maxmemory to 10mb and maxmemory-policy to allkeys-lru. (Lesson 097)
cache_config_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: cache-config
data:
  redis.conf: |
    maxmemory 10mb
    maxmemory-policy allkeys-lru
EOF
}

# 6. Write a StatefulSet named db, with serviceName db and one replica of
# postgres:18-alpine, whose pods have the label app=db. POSTGRES_PASSWORD
# comes from the key password of the Secret db. A volumeClaimTemplate named
# data asks for 1Gi, mounted at /var/lib/postgresql. The readiness probe runs
# pg_isready -U postgres -h 127.0.0.1. (Lesson 094)
db_statefulset_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: db
spec:
  serviceName: db
  replicas: 1
  selector:
    matchLabels:
      app: db
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
        - name: postgres
          image: postgres:18-alpine
          env:
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: db
                  key: password
          readinessProbe:
            exec:
              command: ["pg_isready", "-U", "postgres", "-h", "127.0.0.1"]
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 1Gi
EOF
}

# 7. The StatefulSet db runs Postgres, as in challenge 6. Print only the
# answer of the query `select 6 * 7`, by running psql in its pod, db-0. psql's
# -t leaves out the headings, and -A the padding. (Lesson 094)
six_times_seven() {
    kubectl exec db-0 -- psql -U postgres -t -A -c 'select 6 * 7'
}

# 8. Write a ConfigMap named db-init with a key schema.sql that creates the
# table animals, with one text column, name, and inserts one row for cat.
# (Lesson 095)
db_init_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: db-init
data:
  schema.sql: |
    create table animals (name text);
    insert into animals values ('cat');
EOF
}

# 9. Write a Deployment and a Service, both named memcached, that run one
# replica of memcached:1.6-alpine with at most 32 MB of memory for the cache
# (the argument -m 32), and a tcpSocket readiness probe on port 11211. The
# pods have the label app=memcached. (Lesson 101)
memcached_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: memcached
spec:
  selector:
    app: memcached
  ports:
    - port: 11211
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: memcached
spec:
  replicas: 1
  selector:
    matchLabels:
      app: memcached
  template:
    metadata:
      labels:
        app: memcached
    spec:
      containers:
        - name: memcached
          image: memcached:1.6-alpine
          args: ["-m", "32"]
          readinessProbe:
            tcpSocket:
              port: 11211
EOF
}

# 10. RabbitMQ runs in the pod rabbitmq-0, behind the Service rabbitmq, with
# the user app and the password change-me. Declare a queue named jobs and
# publish three messages to it. (Lesson 100)
three_jobs() {
    kubectl exec rabbitmq-0 -- rabbitmqadmin -H rabbitmq -u app -p change-me declare queue --name jobs
    for n in 1 2 3; do
        kubectl exec rabbitmq-0 -- rabbitmqadmin -H rabbitmq -u app -p change-me publish message --routing-key jobs --payload "job $n"
    done
}
