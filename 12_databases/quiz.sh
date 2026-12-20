# Quiz 12: Databases, caches and queues (lessons 094-102)
#
# Replace each todo with your own commands, then run: ./quiz 12
# Check just one challenge, such as number 3: ./quiz 12 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. The checks run in the namespace quiz, which is empty at the start of
# each check and removed afterwards.
#
# Some challenges ask for a manifest instead of commands: write its YAML
# lines between cat <<'EOF' and EOF, in place of TODO. Several resources go
# in one manifest with a line holding only --- between them.
#
# These checks start real databases, so some take a minute.

# 1. Write a Secret named db with one key, password, whose value is s3cret.
# (Lesson 094)
db_secret_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. Write a Deployment named cache with one replica of redis:8.12-alpine.
# Its pods have the label app=cache, and a readiness probe that runs
# `redis-cli ping`. (Lesson 096)
cache_deployment_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The Deployment cache runs Redis, with pods labelled app=cache. Write a
# Service named cache that sends port 6379 to it. (Lesson 096)
cache_service_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 4. The Deployment cache runs Redis, without a password. Set the key color
# to blue, then print the key's value. (Lesson 096)
set_and_get_color() {
    todo
}

# 5. Write a ConfigMap named cache-config with a key redis.conf that sets
# maxmemory to 10mb and maxmemory-policy to allkeys-lru. (Lesson 097)
cache_config_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. Write a StatefulSet named db, with serviceName db and one replica of
# postgres:18-alpine, whose pods have the label app=db. POSTGRES_PASSWORD
# comes from the key password of the Secret db. A volumeClaimTemplate named
# data asks for 1Gi, mounted at /var/lib/postgresql. The readiness probe runs
# pg_isready -U postgres -h 127.0.0.1. (Lesson 094)
db_statefulset_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. The StatefulSet db runs Postgres, as in challenge 6. Print only the
# answer of the query `select 6 * 7`, by running psql in its pod, db-0. psql's
# -t leaves out the headings, and -A the padding. (Lesson 094)
six_times_seven() {
    todo
}

# 8. Write a ConfigMap named db-init with a key schema.sql that creates the
# table animals, with one text column, name, and inserts one row for cat.
# (Lesson 095)
db_init_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. Write a Deployment and a Service, both named memcached, that run one
# replica of memcached:1.6-alpine with at most 32 MB of memory for the cache
# (the argument -m 32), and a tcpSocket readiness probe on port 11211. The
# pods have the label app=memcached. (Lesson 101)
memcached_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. RabbitMQ runs in the pod rabbitmq-0, behind the Service rabbitmq, with
# the user app and the password change-me. Declare a queue named jobs and
# publish three messages to it. (Lesson 100)
three_jobs() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# retry COMMAND...: runs a command until it succeeds, for up to a minute.
retry() {
    tries=0
    until "$@" > /dev/null 2>&1; do
        tries=$((tries + 1))
        [ "$tries" -ge 60 ] && return 1
        sleep 1
    done
}

# A Redis Deployment named cache, for the challenges that need one.
cache_for_check() {
    kubectl create deployment cache --image=redis:8.12-alpine > /dev/null
    kubectl rollout status deployment/cache --timeout=120s > /dev/null || fail "Redis did not start"
    retry kubectl exec deploy/cache -- redis-cli ping || fail "Redis did not answer"
}

# A Secret and StatefulSet named db running Postgres, written for the check.
db_for_check() {
    kubectl create secret generic db --from-literal=password=s3cret > /dev/null
    kubectl apply -f - > /dev/null <<'EOF'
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
            periodSeconds: 2
          volumeMounts:
            - name: init
              mountPath: /docker-entrypoint-initdb.d
      volumes:
        - name: init
          configMap:
            name: db-init
            optional: true
EOF
    kubectl rollout status statefulset/db --timeout=120s > /dev/null || fail "Postgres did not start"
}

c01_db_secret_manifest() {
    apply_text db_secret_manifest
    expect "$(kubectl get secret db -o jsonpath='{.data.password}' | base64 -d)" "s3cret"
}

c02_cache_deployment_manifest() {
    apply_text cache_deployment_manifest
    kubectl rollout status deployment/cache --timeout=120s > /dev/null || fail "the Deployment cache did not become ready"
    expect "$(kubectl get deployment cache -o jsonpath='{.spec.template.metadata.labels.app}')" "cache"
    expect "$(kubectl get deployment cache -o jsonpath='{.spec.template.spec.containers[0].image}')" "redis:8.12-alpine"
    expect_contains "$(kubectl get deployment cache -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.exec.command}')" "ping"
    expect "$(kubectl exec deploy/cache -- redis-cli ping)" "PONG"
}

c03_cache_service_manifest() {
    cache_for_check
    apply_text cache_service_manifest
    retry kubectl exec deploy/cache -- redis-cli -h cache ping || fail "redis-cli -h cache ping did not get through the Service"
}

c04_set_and_get_color() {
    cache_for_check
    expect_contains "$(set_and_get_color)" "blue"
    expect "$(kubectl exec deploy/cache -- redis-cli get color)" "blue"
}

c05_cache_config_manifest() {
    apply_text cache_config_manifest
    kubectl apply -f - > /dev/null <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: redis
spec:
  containers:
    - name: redis
      image: redis:8.12-alpine
      args: ["/etc/redis/redis.conf"]
      volumeMounts:
        - name: config
          mountPath: /etc/redis
  volumes:
    - name: config
      configMap:
        name: cache-config
EOF
    kubectl wait --for=condition=Ready pod/redis --timeout=60s > /dev/null || fail "Redis did not start with your redis.conf"
    retry kubectl exec redis -- redis-cli ping || fail "Redis did not answer"
    expect "$(kubectl exec redis -- redis-cli config get maxmemory-policy | tail -n 1)" "allkeys-lru"
    expect "$(kubectl exec redis -- redis-cli config get maxmemory | tail -n 1)" "10485760"
}

c06_db_statefulset_manifest() {
    kubectl create secret generic db --from-literal=password=s3cret > /dev/null
    apply_text db_statefulset_manifest
    kubectl rollout status statefulset/db --timeout=120s > /dev/null || fail "the StatefulSet db did not become ready"
    expect "$(kubectl get pvc data-db-0 -o jsonpath='{.status.phase}')" "Bound"
    expect "$(kubectl get pvc data-db-0 -o jsonpath='{.spec.resources.requests.storage}')" "1Gi"
    expect_contains "$(kubectl get statefulset db -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.exec.command}')" "127.0.0.1"
    expect "$(kubectl exec db-0 -- printenv POSTGRES_PASSWORD)" "s3cret"
    expect_contains "$(kubectl exec db-0 -- sh -c 'grep " /var/lib/postgresql " /proc/mounts')" "/var/lib/postgresql"
}

c07_six_times_seven() {
    db_for_check
    expect "$(six_times_seven)" "42"
}

c08_db_init_manifest() {
    apply_text db_init_manifest
    db_for_check
    expect "$(kubectl exec db-0 -- psql -U postgres -t -A -c 'select name from animals')" "cat"
}

c09_memcached_manifest() {
    apply_text memcached_manifest
    kubectl rollout status deployment/memcached --timeout=120s > /dev/null || fail "the Deployment memcached did not become ready"
    expect "$(kubectl get deployment memcached -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.tcpSocket.port}')" "11211"
    kubectl run client --image=busybox:1.38 --restart=Never -- sleep 3600 > /dev/null
    kubectl wait --for=condition=Ready pod/client --timeout=60s > /dev/null || fail "the client pod did not start"
    retry kubectl exec client -- nc -z memcached 11211 || fail "nothing answers on memcached:11211"
    expect_contains "$(kubectl exec client -- sh -c 'printf "stats\r\nquit\r\n" | nc memcached 11211')" "limit_maxbytes 33554432"
}

c10_three_jobs() {
    kubectl create secret generic rabbitmq --from-literal=RABBITMQ_DEFAULT_USER=app --from-literal=RABBITMQ_DEFAULT_PASS=change-me > /dev/null
    kubectl apply -f - > /dev/null <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: rabbitmq
spec:
  selector:
    app: rabbitmq
  ports:
    - name: amqp
      port: 5672
    - name: management
      port: 15672
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: rabbitmq
spec:
  serviceName: rabbitmq
  replicas: 1
  selector:
    matchLabels:
      app: rabbitmq
  template:
    metadata:
      labels:
        app: rabbitmq
    spec:
      containers:
        - name: rabbitmq
          image: rabbitmq:4.4-management-alpine
          envFrom:
            - secretRef:
                name: rabbitmq
          readinessProbe:
            exec:
              command: ["rabbitmq-diagnostics", "-q", "ping"]
            periodSeconds: 5
            timeoutSeconds: 10
          volumeMounts:
            - name: data
              mountPath: /var/lib/rabbitmq
      volumes:
        - name: data
          emptyDir: {}
EOF
    kubectl rollout status statefulset/rabbitmq --timeout=180s > /dev/null || fail "RabbitMQ did not start"
    retry kubectl exec rabbitmq-0 -- rabbitmqadmin -H rabbitmq -u app -p change-me show overview || fail "the RabbitMQ HTTP API did not answer"
    three_jobs > /dev/null
    expect "$(kubectl exec rabbitmq-0 -- rabbitmqctl list_queues -q --no-table-headers name messages | tr -s ' \t' ' ')" "jobs 3"
}
