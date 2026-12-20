# Quiz 8: Scheduling (lessons 068-073)
#
# Replace each todo with your own commands, then run: ./quiz 8
# Check just one challenge, such as number 3: ./quiz 8 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between
# the lines cat <<'EOF' and EOF, in place of TODO, and the check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Everything in it is removed after each check,
# and so are any labels and taints the checks put on nodes.

# 1. Give the node k8s-learn-worker the label tier=frontend. (Lesson 068)
label_worker() {
    todo
}

# 2. The node k8s-learn-worker has the label tier=frontend. Remove it.
# (Lesson 068)
unlabel_worker() {
    todo
}

# 3. A manifest for a pod named fast that runs nginx:1.30-alpine, only on
# nodes with the label disk=ssd. (Lesson 068)
fast_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 4. A manifest for a pod named pinned that runs nginx:1.30-alpine, which
# must run on the node k8s-learn-worker2. Use required node affinity on the
# label kubernetes.io/hostname, not a nodeSelector. (Lesson 069)
pinned_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 5. A manifest for a Deployment named apart, with 2 replicas of
# nginx:1.30-alpine labelled app=apart, whose pods must never share a
# node. (Lesson 070)
apart_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. Put the taint team=blue:NoSchedule on the node k8s-learn-worker2.
# (Lesson 071)
taint_worker2() {
    todo
}

# 7. A manifest for a pod named tolerant that runs nginx:1.30-alpine on the
# node k8s-learn-worker2, which has the taint team=blue:NoSchedule.
# (Lesson 071)
tolerant_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. A manifest for a Deployment named even, with 4 replicas of
# nginx:1.30-alpine labelled app=even, spread over the nodes so that no
# node has more than 1 pod more than another. Leave out the nodes whose
# taints these pods do not tolerate. (Lesson 072)
even_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. A manifest with a PriorityClass named learn-quiz-urgent, with the
# value 5000, and a pod named urgent that runs nginx:1.30-alpine with that
# priority. Separate the two with a line holding only ---. (Lesson 073)
urgent_manifest() {
    cat <<'EOF'
TODO
EOF
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

c01_label_worker() {
    trap 'kubectl label node k8s-learn-worker tier- > /dev/null 2>&1' EXIT
    label_worker > /dev/null
    expect "$(kubectl get node k8s-learn-worker -o jsonpath='{.metadata.labels.tier}')" "frontend"
}

c02_unlabel_worker() {
    trap 'kubectl label node k8s-learn-worker tier- > /dev/null 2>&1' EXIT
    kubectl label node k8s-learn-worker tier=frontend > /dev/null
    unlabel_worker > /dev/null
    expect "$(kubectl get node k8s-learn-worker -o jsonpath='{.metadata.labels.tier}')" ""
}

c03_fast_manifest() {
    trap 'kubectl label node k8s-learn-worker2 disk- > /dev/null 2>&1' EXIT
    kubectl label node k8s-learn-worker2 disk=ssd > /dev/null
    apply_text fast_manifest
    kubectl wait --for=condition=Ready pod/fast --timeout=60s > /dev/null || fail "the pod fast did not start"
    expect "$(kubectl get pod fast -o jsonpath='{.spec.nodeName}')" "k8s-learn-worker2"
}

c04_pinned_manifest() {
    apply_text pinned_manifest
    [ -n "$(kubectl get pod pinned -o jsonpath='{.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution}')" ] ||
        fail "the pod pinned has no required node affinity"
    expect "$(kubectl get pod pinned -o jsonpath='{.spec.nodeSelector}')" ""
    kubectl wait --for=condition=Ready pod/pinned --timeout=60s > /dev/null || fail "the pod pinned did not start"
    expect "$(kubectl get pod pinned -o jsonpath='{.spec.nodeName}')" "k8s-learn-worker2"
}

c05_apart_manifest() {
    apply_text apart_manifest
    kubectl rollout status deployment/apart --timeout=60s > /dev/null || fail "the Deployment apart did not become ready"
    [ -n "$(kubectl get deployment apart -o jsonpath='{.spec.template.spec.affinity.podAntiAffinity}')" ] ||
        fail "the pods of apart have no anti-affinity"
    expect "$(kubectl get pods -l app=apart -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | LC_ALL=C sort -u | wc -l | tr -d ' ')" "2"
}

c06_taint_worker2() {
    trap 'kubectl taint node k8s-learn-worker2 team- > /dev/null 2>&1' EXIT
    taint_worker2 > /dev/null
    expect "$(kubectl get node k8s-learn-worker2 -o jsonpath='{.spec.taints[?(@.key=="team")].value} {.spec.taints[?(@.key=="team")].effect}')" "blue NoSchedule"
}

c07_tolerant_manifest() {
    trap 'kubectl taint node k8s-learn-worker2 team- > /dev/null 2>&1' EXIT
    kubectl taint node k8s-learn-worker2 team=blue:NoSchedule > /dev/null
    apply_text tolerant_manifest
    kubectl wait --for=condition=Ready pod/tolerant --timeout=60s > /dev/null || fail "the pod tolerant did not start"
    expect "$(kubectl get pod tolerant -o jsonpath='{.spec.nodeName}')" "k8s-learn-worker2"
}

c08_even_manifest() {
    apply_text even_manifest
    kubectl rollout status deployment/even --timeout=60s > /dev/null || fail "the Deployment even did not become ready"
    expect "$(kubectl get pods -l app=even -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | LC_ALL=C sort | uniq -c | awk '{print $1}' | tr '\n' ' ')" "2 2 "
    [ -n "$(kubectl get deployment even -o jsonpath='{.spec.template.spec.topologySpreadConstraints}')" ] ||
        fail "the pods of even have no topology spread constraint"
}

c09_urgent_manifest() {
    apply_text urgent_manifest
    expect "$(kubectl get pod urgent -o jsonpath='{.spec.priorityClassName} {.spec.priority}')" "learn-quiz-urgent 5000"
}
