# Worked answers for quiz 10: Declarative files, Kustomize and your own images
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. The folder holds deployment.yaml. Print the differences between that
# file and the deployment web as it is in the cluster now. (Lesson 082)
show_diff() {
    kubectl diff -f deployment.yaml
}

# 2. Write a kustomization.yaml that includes deployment.yaml and
# service.yaml, and puts quiz- in front of every name. (Lessons 083 and 084)
prefix_kustomization() {
    cat <<'EOF'
resources:
  - deployment.yaml
  - service.yaml
namePrefix: quiz-
EOF
}

# 3. Write a kustomization.yaml that includes deployment.yaml and adds the
# label team: blue to everything, in metadata only (not in selectors).
# (Lesson 083)
label_kustomization() {
    cat <<'EOF'
resources:
  - deployment.yaml
labels:
  - pairs:
      team: blue
EOF
}

# 4. deployment.yaml uses the image nginx with no tag. Write a
# kustomization.yaml that includes it and sets nginx's tag to 1.30-alpine.
# (Lesson 083)
image_kustomization() {
    cat <<'EOF'
resources:
  - deployment.yaml
images:
  - name: nginx
    newTag: 1.30-alpine
EOF
}

# 5. The folder holds base/ (deployment.yaml and its kustomization.yaml).
# Write overlays/small/kustomization.yaml, which includes the base and sets
# the deployment web to 2 replicas. (Lesson 084)
small_overlay() {
    cat <<'EOF'
resources:
  - ../../base
replicas:
  - name: web
    count: 2
EOF
}

# 6. Write a kustomization.yaml that includes deployment.yaml and generates
# a ConfigMap named settings holding COLOR=blue and SIZE=large. (Lesson 085)
generator_kustomization() {
    cat <<'EOF'
resources:
  - deployment.yaml
configMapGenerator:
  - name: settings
    literals:
      - COLOR=blue
      - SIZE=large
EOF
}

# 7. The folder app/ holds a kustomization. Send it to the cluster.
# (Lesson 083)
apply_app() {
    kubectl apply -k app
}

# 8. The folder holds a Dockerfile. Build it as k8s-learn-quiz-hello:1.0,
# and copy the image into the nodes of the cluster k8s-learn. (Lesson 086)
build_and_load() {
    docker build -q -t k8s-learn-quiz-hello:1.0 .
    kind load docker-image k8s-learn-quiz-hello:1.0 --name k8s-learn
}

# 9. The image k8s-learn-quiz-local:1.0 has been built and loaded. Write a
# manifest for a pod named local that runs it once (restartPolicy Never),
# and that never tries to download the image. (Lesson 087)
local_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: local
spec:
  restartPolicy: Never
  containers:
    - name: local
      image: k8s-learn-quiz-local:1.0
      imagePullPolicy: Never
EOF
}
