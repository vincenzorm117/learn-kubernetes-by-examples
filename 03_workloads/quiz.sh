# Quiz 3: Deployments and other workloads (lessons 026-037)
#
# Replace each todo with your own commands, then run: ./quiz 3
# Check just one challenge, such as number 3: ./quiz 3 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did.
#
# For a challenge that asks for a manifest, write its YAML between the lines
# cat <<'EOF' and EOF, in place of TODO; the check applies it for you.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Everything in it is removed after each check.

# 1. A ReplicaSet named web that keeps 3 pods running nginx:1.30-alpine,
# with the label app=web. (Lesson 026)
replicaset_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. A Deployment named web that keeps 2 pods running nginx:1.30-alpine,
# with the label app=web. (Lesson 027)
deployment_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The Deployment web is running. Scale it to 4 pods, and do not finish
# until they are all ready. (Lesson 028)
scale_to_four() {
    todo
}

# 4. The Deployment web has just been changed. Go back to the version before.
# (Lesson 030)
undo_web() {
    todo
}

# 5. A Deployment named web, with 2 pods running nginx:1.30-alpine and the
# label app=web, that stops all its old pods before it starts new ones.
# (Lesson 031)
recreate_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. A Deployment named careful, with 3 pods running nginx:1.30-alpine and
# the label app=careful, that during a rollout starts at most one extra pod
# and never has fewer than 3 ready. (Lesson 031)
careful_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. A DaemonSet named agent, with the label app=agent, whose pods run
# nginx:1.30-alpine. (Lesson 032)
daemonset_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. A Job named hello whose pod runs busybox:1.38 and prints: hello from a
# job (Lesson 033)
job_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. A Job named batch that needs 3 pods to succeed, running all 3 at once.
# Each runs busybox:1.38 with the command `sleep 1`. (Lesson 034)
parallel_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. A Job named doomed whose pod runs busybox:1.38 with the command
# `false`, and that gives up after the first failure, with no retries.
# (Lesson 034)
doomed_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 11. A CronJob named nightly that runs busybox:1.38 with the command
# `echo backup` every day at 2:30. (Lesson 035)
cronjob_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 12. Run the CronJob nightly now, as a Job named nightly-now. (Lesson 035)
run_nightly_now() {
    todo
}

# 13. A StatefulSet named db, with 2 pods running nginx:1.30-alpine and the
# label app=db, and the serviceName db. (Lesson 036)
statefulset_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 14. Delete the Deployment web, but leave its ReplicaSet and pods running.
# (Lesson 037)
delete_only_the_deployment() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# A Deployment named web with 2 pods, for the challenges that need one.
web_deployment() {
    kubectl create deployment web --image=nginx:1.30-alpine --replicas=2 > /dev/null
    kubectl rollout status deployment/web --timeout=90s > /dev/null || fail "the Deployment web did not start"
}

c01_replicaset_manifest() {
    apply_text replicaset_manifest
    kubectl wait --for=jsonpath='{.status.readyReplicas}'=3 replicaset/web --timeout=90s > /dev/null || fail "the ReplicaSet web did not get 3 ready pods"
    expect "$(kubectl get pods -l app=web -o name | wc -l | tr -d ' ')" "3"
}

c02_deployment_manifest() {
    apply_text deployment_manifest
    kubectl rollout status deployment/web --timeout=90s > /dev/null || fail "the Deployment web did not become ready"
    expect "$(kubectl get deployment web -o jsonpath='{.status.readyReplicas}')" "2"
    expect "$(kubectl get pods -l app=web -o jsonpath='{.items[0].spec.containers[0].image}')" "nginx:1.30-alpine"
}

c03_scale_to_four() {
    web_deployment
    scale_to_four > /dev/null
    expect "$(kubectl get deployment web -o jsonpath='{.status.readyReplicas}')" "4"
}

c04_undo_web() {
    web_deployment
    kubectl set env deployment/web MODE=new > /dev/null
    kubectl rollout status deployment/web --timeout=90s > /dev/null
    undo_web > /dev/null
    kubectl rollout status deployment/web --timeout=90s > /dev/null
    expect "$(kubectl get deployment web -o jsonpath='{.spec.template.spec.containers[0].env}')" ""
}

c05_recreate_manifest() {
    apply_text recreate_manifest
    expect "$(kubectl get deployment web -o jsonpath='{.spec.strategy.type} {.spec.replicas}')" "Recreate 2"
    kubectl rollout status deployment/web --timeout=90s > /dev/null || fail "the Deployment web did not become ready"
}

c06_careful_manifest() {
    apply_text careful_manifest
    expect "$(kubectl get deployment careful -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge} {.spec.strategy.rollingUpdate.maxUnavailable} {.spec.replicas}')" "1 0 3"
    kubectl rollout status deployment/careful --timeout=90s > /dev/null || fail "the Deployment careful did not become ready"
}

c07_daemonset_manifest() {
    apply_text daemonset_manifest
    kubectl rollout status daemonset/agent --timeout=90s > /dev/null || fail "the DaemonSet agent did not become ready"
    expect "$(kubectl get daemonset agent -o jsonpath='{.status.numberReady}')" "2"
}

c08_job_manifest() {
    apply_text job_manifest
    kubectl wait --for=condition=Complete job/hello --timeout=60s > /dev/null || fail "the Job hello did not complete"
    expect "$(kubectl logs job/hello)" "hello from a job"
}

c09_parallel_manifest() {
    apply_text parallel_manifest
    expect "$(kubectl get job batch -o jsonpath='{.spec.completions} {.spec.parallelism}')" "3 3"
    kubectl wait --for=condition=Complete job/batch --timeout=60s > /dev/null || fail "the Job batch did not complete"
    expect "$(kubectl get job batch -o jsonpath='{.status.succeeded}')" "3"
}

c10_doomed_manifest() {
    apply_text doomed_manifest
    kubectl wait --for=condition=Failed job/doomed --timeout=60s > /dev/null || fail "the Job doomed did not fail"
    expect "$(kubectl get pods -l job-name=doomed -o name | wc -l | tr -d ' ')" "1"
}

c11_cronjob_manifest() {
    apply_text cronjob_manifest
    expect "$(kubectl get cronjob nightly -o jsonpath='{.spec.schedule}')" "30 2 * * *"
    kubectl create job check --from=cronjob/nightly > /dev/null
    kubectl wait --for=condition=Complete job/check --timeout=60s > /dev/null || fail "a Job made from nightly did not complete"
    expect "$(kubectl logs job/check)" "backup"
}

c12_run_nightly_now() {
    kubectl create cronjob nightly --image=busybox:1.38 --schedule='30 2 * * *' -- echo backup > /dev/null
    run_nightly_now > /dev/null
    kubectl wait --for=condition=Complete job/nightly-now --timeout=60s > /dev/null || fail "the Job nightly-now did not complete"
    expect "$(kubectl logs job/nightly-now)" "backup"
}

c13_statefulset_manifest() {
    apply_text statefulset_manifest
    kubectl rollout status statefulset/db --timeout=90s > /dev/null || fail "the StatefulSet db did not become ready"
    expect "$(kubectl get pods -l app=db -o jsonpath='{.items[*].metadata.name}')" "db-0 db-1"
}

c14_delete_only_the_deployment() {
    web_deployment
    delete_only_the_deployment > /dev/null
    sleep 2
    expect "$(kubectl get deployments -o name)" ""
    expect "$(kubectl get replicasets -o name | wc -l | tr -d ' ')" "1"
    expect "$(kubectl get pods -l app=web -o name | wc -l | tr -d ' ')" "2"
}
