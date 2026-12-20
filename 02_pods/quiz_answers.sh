# Worked answers for quiz 2: Pods and manifests
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. A pod named web that runs nginx:1.30-alpine. (Lesson 012)
web_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: web
      image: nginx:1.30-alpine
EOF
}

# 2. A pod named shop that runs nginx:1.30-alpine, with the labels app=shop
# and tier=web. (Lesson 014)
labelled_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: shop
  labels:
    app: shop
    tier: web
spec:
  containers:
    - name: web
      image: nginx:1.30-alpine
EOF
}

# 3. The pod web is running. Give it the label env=prod. (Lesson 014)
label_web() {
    kubectl label pod web env=prod
}

# 4. Print the names of the pods with the label app=shop, one per line, and
# nothing else. (Lessons 015 and 009)
shop_pod_names() {
    kubectl get pods -l app=shop -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}'
}

# 5. Delete every pod whose label tier is cache. (Lesson 015)
delete_cache_pods() {
    kubectl delete pods -l tier=cache
}

# 6. A pod named noted that runs nginx:1.30-alpine, with the annotation
# owner: Ada. (Lesson 016)
annotated_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: noted
  annotations:
    owner: Ada
spec:
  containers:
    - name: web
      image: nginx:1.30-alpine
EOF
}

# 7. A pod named hello that runs busybox:1.38 once (it is never restarted),
# with the command echo and the arguments hello and world. (Lesson 017)
hello_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: hello
spec:
  restartPolicy: Never
  containers:
    - name: hello
      image: busybox:1.38
      command: ["echo"]
      args: ["hello", "world"]
EOF
}

# 8. A pod named colour that runs busybox:1.38 once, with the environment
# variable COLOR set to blue, and the command `printenv COLOR`.
# (Lesson 018)
colour_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: colour
spec:
  restartPolicy: Never
  containers:
    - name: colour
      image: busybox:1.38
      env:
        - name: COLOR
          value: blue
      command: ["printenv", "COLOR"]
EOF
}

# 9. A pod named duo with two containers: web, running nginx:1.30-alpine,
# and helper, running busybox:1.38 with the command `sleep 3600`.
# (Lesson 019)
duo_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: duo
spec:
  containers:
    - name: web
      image: nginx:1.30-alpine
    - name: helper
      image: busybox:1.38
      command: ["sleep", "3600"]
EOF
}

# 10. A pod named web that runs nginx:1.30-alpine, after an init container
# named wait, running busybox:1.38 with the command `sleep 2`. (Lesson 020)
init_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  initContainers:
    - name: wait
      image: busybox:1.38
      command: ["sleep", "2"]
  containers:
    - name: web
      image: nginx:1.30-alpine
EOF
}

# 11. A pod named app whose main container, main, runs nginx:1.30-alpine,
# with a sidecar container named helper running busybox:1.38 with the
# command `sleep 3600`. (Lesson 021)
sidecar_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
spec:
  initContainers:
    - name: helper
      image: busybox:1.38
      restartPolicy: Always
      command: ["sleep", "3600"]
  containers:
    - name: main
      image: nginx:1.30-alpine
EOF
}

# 12. A pod named once that runs busybox:1.38 with the command `false`, and
# that is never started again. (Lesson 022)
once_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: once
spec:
  restartPolicy: Never
  containers:
    - name: once
      image: busybox:1.38
      command: ["false"]
EOF
}

# 13. A pod named sized that runs nginx:1.30-alpine, requesting 50m of CPU
# and 32Mi of memory, with a memory limit of 64Mi. (Lesson 023)
sized_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: sized
spec:
  containers:
    - name: web
      image: nginx:1.30-alpine
      resources:
        requests:
          cpu: 50m
          memory: 32Mi
        limits:
          memory: 64Mi
EOF
}

# 14. Print only the phase of the pod done. (Lesson 024)
phase_of_done() {
    kubectl get pod done -o jsonpath='{.status.phase}'
}
