# Worked answers for quiz 7: Probes and shutdown
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. A manifest for a pod named live that runs busybox:1.38 with the
# command `sleep 3600`. Give it a liveness probe that runs `cat /tmp/ok`
# every 2 seconds and restarts the container after 1 failure. (/tmp/ok
# never exists, so it should be restarted soon.) (Lesson 062)
live_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: live
spec:
  # Not required, but it makes each restart quick, as sleep ignores SIGTERM.
  terminationGracePeriodSeconds: 1
  containers:
    - name: app
      image: busybox:1.38
      command: ["sleep", "3600"]
      livenessProbe:
        exec:
          command: ["cat", "/tmp/ok"]
        periodSeconds: 2
        failureThreshold: 1
EOF
}

# 2. A manifest for a pod named web that runs nginx:1.30-alpine, with a
# readiness probe that fetches the page / on port 80. (Lesson 063)
web_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: nginx
      image: nginx:1.30-alpine
      readinessProbe:
        httpGet:
          path: /
          port: 80
EOF
}

# 3. A manifest for a pod named waiting that runs nginx:1.30-alpine, with a
# readiness probe that fetches /missing.html on port 80, so that it runs
# but never becomes ready. (Lesson 063)
waiting_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: waiting
spec:
  containers:
    - name: nginx
      image: nginx:1.30-alpine
      readinessProbe:
        httpGet:
          path: /missing.html
          port: 80
        periodSeconds: 2
EOF
}

# 4. A manifest for a pod named slow that runs busybox:1.38 with the
# command sh -c 'sleep 5; touch /tmp/started; sleep 3600'. Its liveness
# probe runs `cat /tmp/started` every second and allows only 1 failure, so
# it also needs a startup probe that runs the same command and gives the
# program at least 20 seconds to start. It must become ready without
# restarting. (Lesson 064)
slow_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: slow
spec:
  containers:
    - name: app
      image: busybox:1.38
      command: ["sh", "-c", "sleep 5; touch /tmp/started; sleep 3600"]
      startupProbe:
        exec:
          command: ["cat", "/tmp/started"]
        periodSeconds: 1
        failureThreshold: 20
      livenessProbe:
        exec:
          command: ["cat", "/tmp/started"]
        periodSeconds: 1
        failureThreshold: 1
EOF
}

# 5. A manifest for a pod named quick that runs busybox:1.38 with the
# command `sleep 3600`, which is given only 1 second to stop when it is
# deleted. (Lesson 065)
quick_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: quick
spec:
  terminationGracePeriodSeconds: 1
  containers:
    - name: app
      image: busybox:1.38
      command: ["sleep", "3600"]
EOF
}

# 6. A manifest for a pod named tidy that runs nginx:1.30-alpine, with a
# preStop hook that runs `sleep 1` before the container is stopped.
# (Lesson 065)
tidy_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tidy
spec:
  containers:
    - name: nginx
      image: nginx:1.30-alpine
      lifecycle:
        preStop:
          exec:
            command: ["sleep", "1"]
EOF
}

# 7. Stop new pods from being scheduled on the node k8s-learn-worker2,
# without evicting the ones it has. (Lesson 066)
cordon_worker2() {
    kubectl cordon k8s-learn-worker2
}

# 8. A manifest for a PodDisruptionBudget named web that keeps at least 1
# of the pods labelled app=web available. (Lesson 067)
web_budget_manifest() {
    cat <<'EOF'
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: web
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: web
EOF
}
