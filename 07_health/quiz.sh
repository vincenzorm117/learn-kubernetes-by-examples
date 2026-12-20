# Quiz 7: Probes and shutdown (lessons 062-067)
#
# Replace each todo with your own commands, then run: ./quiz 7
# Check just one challenge, such as number 3: ./quiz 7 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between
# the lines cat <<'EOF' and EOF, in place of TODO, and the check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Everything in it is removed after each check.

# 1. A manifest for a pod named live that runs busybox:1.38 with the
# command `sleep 3600`. Give it a liveness probe that runs `cat /tmp/ok`
# every 2 seconds and restarts the container after 1 failure. (/tmp/ok
# never exists, so it should be restarted soon.) (Lesson 062)
live_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. A manifest for a pod named web that runs nginx:1.30-alpine, with a
# readiness probe that fetches the page / on port 80. (Lesson 063)
web_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. A manifest for a pod named waiting that runs nginx:1.30-alpine, with a
# readiness probe that fetches /missing.html on port 80, so that it runs
# but never becomes ready. (Lesson 063)
waiting_manifest() {
    cat <<'EOF'
TODO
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
TODO
EOF
}

# 5. A manifest for a pod named quick that runs busybox:1.38 with the
# command `sleep 3600`, which is given only 1 second to stop when it is
# deleted. (Lesson 065)
quick_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. A manifest for a pod named tidy that runs nginx:1.30-alpine, with a
# preStop hook that runs `sleep 1` before the container is stopped.
# (Lesson 065)
tidy_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. Stop new pods from being scheduled on the node k8s-learn-worker2,
# without evicting the ones it has. (Lesson 066)
cordon_worker2() {
    todo
}

# 8. A manifest for a PodDisruptionBudget named web that keeps at least 1
# of the pods labelled app=web available. (Lesson 067)
web_budget_manifest() {
    cat <<'EOF'
TODO
EOF
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

c01_live_manifest() {
    apply_text live_manifest
    expect "$(kubectl get pod live -o jsonpath='{.spec.containers[0].image} {.spec.containers[0].livenessProbe.exec.command}')" 'busybox:1.38 ["cat","/tmp/ok"]'
    kubectl wait --for=jsonpath='{.status.containerStatuses[0].restartCount}'=1 pod/live --timeout=90s > /dev/null ||
        fail "the pod live was not restarted"
}

c02_web_manifest() {
    apply_text web_manifest
    expect "$(kubectl get pod web -o jsonpath='{.spec.containers[0].readinessProbe.httpGet.path} {.spec.containers[0].readinessProbe.httpGet.port}')" "/ 80"
    kubectl wait --for=condition=Ready pod/web --timeout=60s > /dev/null || fail "the pod web did not become ready"
}

c03_waiting_manifest() {
    apply_text waiting_manifest
    expect "$(kubectl get pod waiting -o jsonpath='{.spec.containers[0].readinessProbe.httpGet.path}')" "/missing.html"
    kubectl wait --for=jsonpath='{.status.phase}'=Running pod/waiting --timeout=60s > /dev/null || fail "the pod waiting did not start"
    sleep 15
    expect "$(kubectl get pod waiting -o jsonpath='{.status.phase} ready={.status.containerStatuses[0].ready}')" "Running ready=false"
}

c04_slow_manifest() {
    apply_text slow_manifest
    expect "$(kubectl get pod slow -o jsonpath='{.spec.containers[0].livenessProbe.periodSeconds} {.spec.containers[0].livenessProbe.failureThreshold}')" "1 1"
    [ -n "$(kubectl get pod slow -o jsonpath='{.spec.containers[0].startupProbe}')" ] || fail "the pod slow has no startup probe"
    kubectl wait --for=condition=Ready pod/slow --timeout=60s > /dev/null || fail "the pod slow did not become ready"
    expect "$(kubectl get pod slow -o jsonpath='{.status.containerStatuses[0].restartCount}')" "0"
}

c05_quick_manifest() {
    apply_text quick_manifest
    expect "$(kubectl get pod quick -o jsonpath='{.spec.terminationGracePeriodSeconds}')" "1"
    kubectl wait --for=condition=Ready pod/quick --timeout=60s > /dev/null || fail "the pod quick did not start"
    start=$(date +%s)
    kubectl delete pod quick > /dev/null
    [ $(( $(date +%s) - start )) -le 6 ] || fail "deleting quick took more than 6 seconds"
}

c06_tidy_manifest() {
    apply_text tidy_manifest
    expect "$(kubectl get pod tidy -o jsonpath='{.spec.containers[0].lifecycle.preStop.exec.command}')" '["sleep","1"]'
    kubectl wait --for=condition=Ready pod/tidy --timeout=60s > /dev/null || fail "the pod tidy did not start"
}

c07_cordon_worker2() {
    trap 'kubectl uncordon k8s-learn-worker2 > /dev/null 2>&1' EXIT
    cordon_worker2 > /dev/null
    expect "$(kubectl get node k8s-learn-worker2 -o jsonpath='{.spec.unschedulable}')" "true"
}

c08_web_budget_manifest() {
    apply_text web_budget_manifest
    expect "$(kubectl get pdb web -o jsonpath='{.spec.minAvailable} {.spec.selector.matchLabels.app}')" "1 web"
}
