# Worked answers for quiz 3: Deployments and other workloads
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. A ReplicaSet named web that keeps 3 pods running nginx:1.30-alpine,
# with the label app=web. (Lesson 026)
replicaset_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
EOF
}

# 2. A Deployment named web that keeps 2 pods running nginx:1.30-alpine,
# with the label app=web. (Lesson 027)
deployment_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
EOF
}

# 3. The Deployment web is running. Scale it to 4 pods, and do not finish
# until they are all ready. (Lesson 028)
scale_to_four() {
    kubectl scale deployment/web --replicas=4
    kubectl rollout status deployment/web
}

# 4. The Deployment web has just been changed. Go back to the version before.
# (Lesson 030)
undo_web() {
    kubectl rollout undo deployment/web
}

# 5. A Deployment named web, with 2 pods running nginx:1.30-alpine and the
# label app=web, that stops all its old pods before it starts new ones.
# (Lesson 031)
recreate_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
EOF
}

# 6. A Deployment named careful, with 3 pods running nginx:1.30-alpine and
# the label app=careful, that during a rollout starts at most one extra pod
# and never has fewer than 3 ready. (Lesson 031)
careful_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: careful
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: careful
  template:
    metadata:
      labels:
        app: careful
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
EOF
}

# 7. A DaemonSet named agent, with the label app=agent, whose pods run
# nginx:1.30-alpine. (Lesson 032)
daemonset_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: agent
spec:
  selector:
    matchLabels:
      app: agent
  template:
    metadata:
      labels:
        app: agent
    spec:
      containers:
        - name: agent
          image: nginx:1.30-alpine
EOF
}

# 8. A Job named hello whose pod runs busybox:1.38 and prints: hello from a
# job (Lesson 033)
job_manifest() {
    cat <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: hello
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: hello
          image: busybox:1.38
          command: ["echo", "hello from a job"]
EOF
}

# 9. A Job named batch that needs 3 pods to succeed, running all 3 at once.
# Each runs busybox:1.38 with the command `sleep 1`. (Lesson 034)
parallel_manifest() {
    cat <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: batch
spec:
  completions: 3
  parallelism: 3
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: work
          image: busybox:1.38
          command: ["sleep", "1"]
EOF
}

# 10. A Job named doomed whose pod runs busybox:1.38 with the command
# `false`, and that gives up after the first failure, with no retries.
# (Lesson 034)
doomed_manifest() {
    cat <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: doomed
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: work
          image: busybox:1.38
          command: ["false"]
EOF
}

# 11. A CronJob named nightly that runs busybox:1.38 with the command
# `echo backup` every day at 2:30. (Lesson 035)
cronjob_manifest() {
    cat <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly
spec:
  schedule: "30 2 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: backup
              image: busybox:1.38
              command: ["echo", "backup"]
EOF
}

# 12. Run the CronJob nightly now, as a Job named nightly-now. (Lesson 035)
run_nightly_now() {
    kubectl create job nightly-now --from=cronjob/nightly
}

# 13. A StatefulSet named db, with 2 pods running nginx:1.30-alpine and the
# label app=db, and the serviceName db. (Lesson 036)
statefulset_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: db
spec:
  serviceName: db
  replicas: 2
  selector:
    matchLabels:
      app: db
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
        - name: db
          image: nginx:1.30-alpine
EOF
}

# 14. Delete the Deployment web, but leave its ReplicaSet and pods running.
# (Lesson 037)
delete_only_the_deployment() {
    kubectl delete deployment web --cascade=orphan
}
