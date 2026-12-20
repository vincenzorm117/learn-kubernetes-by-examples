# Quiz 9: Namespaces and access control (lessons 074-081)
#
# Replace each todo with your own commands, then run: ./quiz 9
# Check just one challenge, such as number 3: ./quiz 9 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between
# the lines cat <<'EOF' and EOF, in place of TODO, and the check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Everything in it is removed after each check. A
# service account named robot in it is, in full,
# system:serviceaccount:quiz:robot.

# 1. Make a namespace named learn-quiz-team. (Lesson 074)
make_namespace() {
    todo
}

# 2. Print the names of the pods in the namespace kube-system, one per
# line, and nothing else. (Lessons 074 and 009)
system_pods() {
    todo
}

# 3. A manifest for a ResourceQuota named small that allows at most 1 pod
# in the current namespace. (Lesson 075)
small_quota_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 4. A manifest for a LimitRange named defaults that gives each container
# in the current namespace a memory limit of 128Mi when it sets none.
# (Lesson 076)
defaults_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 5. Make a service account named robot. (Lesson 077)
make_robot() {
    todo
}

# 6. A manifest for a Role named pod-reader that may get and list pods, and
# a RoleBinding named robot-reads-pods that gives it to the service account
# robot. Separate them with a line holding only ---. (Lesson 078)
pod_reader_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. Print yes or no: may the service account robot delete pods in the
# current namespace? (Lessons 077 and 078)
robot_may_delete() {
    todo
}

# 8. A manifest for a ClusterRole named learn-quiz-node-reader that may get
# and list nodes, and a ClusterRoleBinding named learn-quiz-node-reader
# that gives it to the service account robot. (Lesson 079)
node_reader_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. A manifest for a pod named locked that runs busybox:1.38 with the
# command `sleep 3600`, as user 1000, with a read-only root filesystem.
# (Lesson 080)
locked_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. Make the namespace quiz refuse pods that break the restricted Pod
# Security standard. (Lesson 081)
restrict_quiz() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

c01_make_namespace() {
    make_namespace > /dev/null
    expect "$(kubectl get namespace learn-quiz-team -o jsonpath='{.status.phase}')" "Active"
}

c02_system_pods() {
    expect "$(system_pods | LC_ALL=C sort)" "$(kubectl get pods -n kube-system -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | LC_ALL=C sort)"
}

c03_small_quota_manifest() {
    apply_text small_quota_manifest
    expect "$(kubectl get resourcequota small -o jsonpath='{.spec.hard.pods}')" "1"
    kubectl run one --image=nginx:1.30-alpine > /dev/null || fail "the first pod was refused"
    if kubectl run two --image=nginx:1.30-alpine > /dev/null 2>&1; then
        fail "a second pod was allowed"
    fi
}

c04_defaults_manifest() {
    apply_text defaults_manifest
    kubectl run plain --image=nginx:1.30-alpine > /dev/null
    expect "$(kubectl get pod plain -o jsonpath='{.spec.containers[0].resources.limits.memory}')" "128Mi"
}

c05_make_robot() {
    make_robot > /dev/null
    expect "$(kubectl get serviceaccount robot -o name)" "serviceaccount/robot"
}

c06_pod_reader_manifest() {
    kubectl create serviceaccount robot > /dev/null
    apply_text pod_reader_manifest
    expect "$(kubectl auth can-i list pods --as=system:serviceaccount:quiz:robot)" "yes"
    expect "$(kubectl auth can-i get pods --as=system:serviceaccount:quiz:robot)" "yes"
    expect "$(kubectl auth can-i delete pods --as=system:serviceaccount:quiz:robot)" "no"
    expect "$(kubectl get role pod-reader -o name) $(kubectl get rolebinding robot-reads-pods -o name)" \
        "role.rbac.authorization.k8s.io/pod-reader rolebinding.rbac.authorization.k8s.io/robot-reads-pods"
}

c07_robot_may_delete() {
    kubectl create serviceaccount robot > /dev/null
    expect "$(robot_may_delete)" "no"
    kubectl create role pod-deleter --verb=delete --resource=pods > /dev/null
    kubectl create rolebinding robot-deletes --role=pod-deleter --serviceaccount=quiz:robot > /dev/null
    expect "$(robot_may_delete)" "yes"
}

c08_node_reader_manifest() {
    kubectl create serviceaccount robot > /dev/null
    apply_text node_reader_manifest
    expect "$(kubectl auth can-i list nodes --as=system:serviceaccount:quiz:robot)" "yes"
    expect "$(kubectl auth can-i delete nodes --as=system:serviceaccount:quiz:robot)" "no"
}

c09_locked_manifest() {
    apply_text locked_manifest
    kubectl wait --for=condition=Ready pod/locked --timeout=60s > /dev/null || fail "the pod locked did not start"
    expect "$(kubectl exec locked -- id -u)" "1000"
    if kubectl exec locked -- touch /file > /dev/null 2>&1; then
        fail "the root filesystem of locked is writable"
    fi
}

c10_restrict_quiz() {
    restrict_quiz > /dev/null
    expect "$(kubectl get namespace quiz -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')" "restricted"
    expect_contains "$(kubectl run plain --image=nginx:1.30-alpine 2>&1)" "violates PodSecurity"
}
