# Quiz 10: Declarative files, Kustomize and your own images (lessons 082-087)
#
# Replace each todo with your own commands, then run: ./quiz 10
# Check just one challenge, such as number 3: ./quiz 10 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. The checks run in an empty folder, in a namespace of their own
# called quiz, which kubectl uses without being told.
#
# Some challenges ask for a file, such as a kustomization.yaml. Write its
# lines between cat <<'EOF' and EOF, in place of TODO, and the check saves
# it under the name the challenge gives. The files it refers to, such as
# deployment.yaml, are made by the check, and are listed below the line.

# 1. The folder holds deployment.yaml. Print the differences between that
# file and the deployment web as it is in the cluster now. (Lesson 082)
show_diff() {
    todo
}

# 2. Write a kustomization.yaml that includes deployment.yaml and
# service.yaml, and puts quiz- in front of every name. (Lessons 083 and 084)
prefix_kustomization() {
    cat <<'EOF'
TODO
EOF
}

# 3. Write a kustomization.yaml that includes deployment.yaml and adds the
# label team: blue to everything, in metadata only (not in selectors).
# (Lesson 083)
label_kustomization() {
    cat <<'EOF'
TODO
EOF
}

# 4. deployment.yaml uses the image nginx with no tag. Write a
# kustomization.yaml that includes it and sets nginx's tag to 1.30-alpine.
# (Lesson 083)
image_kustomization() {
    cat <<'EOF'
TODO
EOF
}

# 5. The folder holds base/ (deployment.yaml and its kustomization.yaml).
# Write overlays/small/kustomization.yaml, which includes the base and sets
# the deployment web to 2 replicas. (Lesson 084)
small_overlay() {
    cat <<'EOF'
TODO
EOF
}

# 6. Write a kustomization.yaml that includes deployment.yaml and generates
# a ConfigMap named settings holding COLOR=blue and SIZE=large. (Lesson 085)
generator_kustomization() {
    cat <<'EOF'
TODO
EOF
}

# 7. The folder app/ holds a kustomization. Send it to the cluster.
# (Lesson 083)
apply_app() {
    todo
}

# 8. The folder holds a Dockerfile. Build it as k8s-learn-quiz-hello:1.0,
# and copy the image into the nodes of the cluster k8s-learn. (Lesson 086)
build_and_load() {
    todo
}

# 9. The image k8s-learn-quiz-local:1.0 has been built and loaded. Write a
# manifest for a pod named local that runs it once (restartPolicy Never),
# and that never tries to download the image. (Lesson 087)
local_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Writes deployment.yaml: a deployment named web, with the image given.
write_deployment() {
    cat > deployment.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: ${2:-1}
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: nginx
          image: ${1:-nginx:1.30-alpine}
EOF
}

write_service() {
    cat > service.yaml <<'EOF'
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
}

c01_show_diff() {
    write_deployment nginx:1.30-alpine 1
    kubectl apply -f deployment.yaml > /dev/null
    write_deployment nginx:1.30-alpine 4
    expect_contains "$(show_diff)" "+  replicas: 4"
}

c02_prefix_kustomization() {
    write_deployment
    write_service
    text_of prefix_kustomization > kustomization.yaml
    out=$(kubectl kustomize .) || fail "kubectl kustomize failed"
    expect_contains "$out" "name: quiz-web"
    expect "$(printf '%s\n' "$out" | grep -c 'name: quiz-web')" "2"
}

c03_label_kustomization() {
    write_deployment
    text_of label_kustomization > kustomization.yaml
    kubectl apply -k . > /dev/null || fail "kubectl apply -k failed"
    expect "$(kubectl get deployment web -o jsonpath='{.metadata.labels.team}')" "blue"
    expect "$(kubectl get deployment web -o jsonpath='{.spec.selector.matchLabels.team}')" ""
}

c04_image_kustomization() {
    write_deployment nginx
    text_of image_kustomization > kustomization.yaml
    out=$(kubectl kustomize .) || fail "kubectl kustomize failed"
    expect_contains "$out" "image: nginx:1.30-alpine"
}

c05_small_overlay() {
    mkdir -p base overlays/small
    (cd base && write_deployment)
    printf 'resources:\n  - deployment.yaml\n' > base/kustomization.yaml
    text_of small_overlay > overlays/small/kustomization.yaml
    out=$(kubectl kustomize overlays/small) || fail "kubectl kustomize failed"
    expect_contains "$out" "replicas: 2"
    expect_contains "$out" "name: web"
}

c06_generator_kustomization() {
    write_deployment
    text_of generator_kustomization > kustomization.yaml
    kubectl apply -k . > /dev/null || fail "kubectl apply -k failed"
    name=$(kubectl get configmaps -o name | grep '^configmap/settings')
    [ -n "$name" ] || fail "no ConfigMap whose name starts with settings"
    expect "$(kubectl get "$name" -o jsonpath='{.data.COLOR} {.data.SIZE}')" "blue large"
}

c07_apply_app() {
    mkdir app
    (cd app && write_deployment && printf 'resources:\n  - deployment.yaml\n' > kustomization.yaml)
    apply_app > /dev/null
    kubectl get deployment web > /dev/null 2>&1 || fail "there is no deployment web"
}

c08_build_and_load() {
    printf 'FROM busybox:1.38\nCMD ["echo", "built for the quiz"]\n' > Dockerfile
    build_and_load > /dev/null 2>&1
    kubectl run check --image=k8s-learn-quiz-hello:1.0 --image-pull-policy=Never --restart=Never > /dev/null
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/check --timeout=60s > /dev/null ||
        fail "a pod could not run k8s-learn-quiz-hello:1.0 from the nodes"
    expect "$(kubectl logs check)" "built for the quiz"
}

c09_local_pod_manifest() {
    printf 'FROM busybox:1.38\nCMD ["echo", "local image"]\n' > Dockerfile
    docker build -q -t k8s-learn-quiz-local:1.0 . > /dev/null || fail "could not build the image for the check"
    kind load docker-image k8s-learn-quiz-local:1.0 --name k8s-learn > /dev/null 2>&1 || fail "could not load the image for the check"
    apply_text local_pod_manifest
    expect "$(kubectl get pod local -o jsonpath='{.spec.containers[0].imagePullPolicy}')" "Never"
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/local --timeout=60s > /dev/null || fail "the pod local did not finish"
    expect "$(kubectl logs local)" "local image"
}
