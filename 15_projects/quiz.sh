# Quiz 15: Putting it together (lessons 117-120)
#
# Replace each TODO with your own answer, then run: ./quiz 15
# Check just one challenge, such as number 3: ./quiz 15 3
# Worked answers: quiz_answers.sh, next to this file
#
# These challenges are larger: each asks for a whole file. Write the file's
# lines between `cat <<'EOF'` and `EOF`, in place of TODO. Several
# manifests can go in one file, separated by lines holding only ---.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# and helm use without being told. Everything in it is removed after each
# check.

# 1. Redis for an app to use: a Deployment named cache, with one replica of
# redis:8.12-alpine and the label app: cache on its pods, and a readiness
# probe that runs `redis-cli ping`; and a Service named cache, on port 6379.
# (Lessons 117 and 120)
cache_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. A small website: a ConfigMap named page whose key index.html holds the
# text Hello from the quiz; a Deployment named web with two replicas of
# nginx:1.30-alpine that serves that file, by mounting the ConfigMap at
# /usr/share/nginx/html, and has a readiness probe that fetches / on port
# 80; and a Service named web on port 80. (Lesson 117)
website_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The check puts a Kustomize base in the folder base/: a Deployment named
# web with one replica, and a Service named web. Write the kustomization.yaml
# of an overlay in the folder prod/, next to base/, that uses the base, runs
# three replicas of web, puts prod- in front of every name, and adds the
# label env: prod to everything. (Lesson 118)
prod_kustomization() {
    cat <<'EOF'
TODO
EOF
}

# 4. The check makes a Helm chart in the folder chart/, with this
# values.yaml:
#
#     replicas: 1
#     image: nginx:1.30-alpine
#
# Write its template, templates/deployment.yaml: a Deployment named after
# the release, with as many replicas as the value replicas, running the
# image in the value image. Its pods need a label that its selector matches.
# (Lesson 119)
deployment_template() {
    cat <<'EOF'
TODO
EOF
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

c01_cache_manifest() {
    apply_text cache_manifest
    kubectl rollout status deployment/cache --timeout=120s > /dev/null || fail "the Deployment cache did not become ready"
    expect "$(kubectl get deployment cache -o jsonpath='{.spec.template.spec.containers[0].image} {.spec.template.metadata.labels.app}')" "redis:8.12-alpine cache"
    expect_contains "$(kubectl get deployment cache -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.exec.command}')" "ping"
    expect "$(kubectl run client --image=redis:8.12-alpine --rm -i -q --restart=Never -- sh -c 'sleep 1; redis-cli -h cache ping')" "PONG"
}

c02_website_manifest() {
    apply_text website_manifest
    kubectl rollout status deployment/web --timeout=120s > /dev/null || fail "the Deployment web did not become ready"
    expect "$(kubectl get deployment web -o jsonpath='{.status.readyReplicas}')" "2"
    expect "$(kubectl get deployment web -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}')" "/"
    expect "$(kubectl run client --image=busybox:1.38 --rm -i -q --restart=Never -- sh -c 'sleep 1; wget -q -O - http://web')" "Hello from the quiz"
}

c03_prod_kustomization() {
    mkdir base prod
    cat > base/kustomization.yaml <<'EOF'
resources:
  - web.yaml
EOF
    cat > base/web.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 1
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
---
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
EOF
    text_of prod_kustomization > prod/kustomization.yaml
    kubectl kustomize prod > built.yaml 2>&1 || fail "$(cat built.yaml)"
    kubectl apply -k prod > /dev/null || fail "kubectl apply -k prod failed"
    kubectl rollout status deployment/prod-web --timeout=120s > /dev/null || fail "the Deployment prod-web did not become ready"
    expect "$(kubectl get deployment prod-web -o jsonpath='{.status.readyReplicas} {.metadata.labels.env}')" "3 prod"
    expect "$(kubectl get service prod-web -o jsonpath='{.metadata.labels.env}')" "prod"
}

c04_deployment_template() {
    mkdir -p chart/templates
    cat > chart/Chart.yaml <<'EOF'
apiVersion: v2
name: quiz
version: 0.1.0
EOF
    cat > chart/values.yaml <<'EOF'
replicas: 1
image: nginx:1.30-alpine
EOF
    text_of deployment_template > chart/templates/deployment.yaml
    out=$(helm template quizapp chart --set replicas=2 --set image=nginx:1.30-alpine 2>&1) || fail "$out"
    expect_contains "$out" "name: quizapp"
    expect_contains "$out" "replicas: 2"
    helm install quizapp chart --wait --timeout 2m > /dev/null || fail "helm install failed"
    expect "$(kubectl get deployment quizapp -o jsonpath='{.status.readyReplicas} {.spec.template.spec.containers[0].image}')" "1 nginx:1.30-alpine"
    helm uninstall quizapp > /dev/null
}
