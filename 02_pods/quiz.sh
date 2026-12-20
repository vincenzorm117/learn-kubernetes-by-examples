# Quiz 2: Pods and manifests (lessons 012-025)
#
# Replace each todo with your own commands, then run: ./quiz 2
# Check just one challenge, such as number 3: ./quiz 2 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did.
#
# Most challenges here ask for a manifest. Write its YAML between the lines
# cat <<'EOF' and EOF, in place of TODO; the check applies it for you.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Everything in it is removed after each check.

# 1. A pod named web that runs nginx:1.30-alpine. (Lesson 012)
web_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. A pod named shop that runs nginx:1.30-alpine, with the labels app=shop
# and tier=web. (Lesson 014)
labelled_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The pod web is running. Give it the label env=prod. (Lesson 014)
label_web() {
    todo
}

# 4. Print the names of the pods with the label app=shop, one per line, and
# nothing else. (Lessons 015 and 009)
shop_pod_names() {
    todo
}

# 5. Delete every pod whose label tier is cache. (Lesson 015)
delete_cache_pods() {
    todo
}

# 6. A pod named noted that runs nginx:1.30-alpine, with the annotation
# owner: Ada. (Lesson 016)
annotated_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. A pod named hello that runs busybox:1.38 once (it is never restarted),
# with the command echo and the arguments hello and world. (Lesson 017)
hello_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. A pod named colour that runs busybox:1.38 once, with the environment
# variable COLOR set to blue, and the command `printenv COLOR`.
# (Lesson 018)
colour_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. A pod named duo with two containers: web, running nginx:1.30-alpine,
# and helper, running busybox:1.38 with the command `sleep 3600`.
# (Lesson 019)
duo_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. A pod named web that runs nginx:1.30-alpine, after an init container
# named wait, running busybox:1.38 with the command `sleep 2`. (Lesson 020)
init_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 11. A pod named app whose main container, main, runs nginx:1.30-alpine,
# with a sidecar container named helper running busybox:1.38 with the
# command `sleep 3600`. (Lesson 021)
sidecar_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 12. A pod named once that runs busybox:1.38 with the command `false`, and
# that is never started again. (Lesson 022)
once_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 13. A pod named sized that runs nginx:1.30-alpine, requesting 50m of CPU
# and 32Mi of memory, with a memory limit of 64Mi. (Lesson 023)
sized_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 14. Print only the phase of the pod done. (Lesson 024)
phase_of_done() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# field POD JSONPATH: one field of a pod.
field() {
    kubectl get pod "$1" -o jsonpath="{$2}"
}

ready() {
    kubectl wait --for=condition=Ready "pod/$1" --timeout=60s > /dev/null || fail "the pod $1 did not become ready"
}

finished() {
    kubectl wait --for=jsonpath='{.status.phase}'="$2" "pod/$1" --timeout=60s > /dev/null ||
        fail "the pod $1 did not end up $2; it is $(field "$1" .status.phase)"
}

c01_web_manifest() {
    apply_text web_manifest
    ready web
    expect "$(field web .spec.containers[0].image)" "nginx:1.30-alpine"
}

c02_labelled_manifest() {
    apply_text labelled_manifest
    expect "$(field shop .metadata.labels.app) $(field shop .metadata.labels.tier)" "shop web"
}

c03_label_web() {
    kubectl run web --image=nginx:1.30-alpine > /dev/null
    label_web > /dev/null
    expect "$(field web .metadata.labels.env)" "prod"
}

shop_pods() {
    kubectl run shop-web --image=nginx:1.30-alpine --labels=app=shop,tier=web > /dev/null
    kubectl run shop-cache --image=nginx:1.30-alpine --labels=app=shop,tier=cache > /dev/null
    kubectl run blog-cache --image=nginx:1.30-alpine --labels=app=blog,tier=cache > /dev/null
}

c04_shop_pod_names() {
    shop_pods
    expect "$(shop_pod_names | LC_ALL=C sort)" "shop-cache
shop-web"
}

c05_delete_cache_pods() {
    shop_pods
    delete_cache_pods > /dev/null
    kubectl wait --for=delete pod/shop-cache pod/blog-cache --timeout=60s > /dev/null 2>&1
    expect "$(kubectl get pods -o name)" "pod/shop-web"
}

c06_annotated_manifest() {
    apply_text annotated_manifest
    expect "$(field noted .metadata.annotations.owner)" "Ada"
}

c07_hello_manifest() {
    apply_text hello_manifest
    finished hello Succeeded
    expect "$(kubectl logs hello)" "hello world"
    expect "$(field hello .spec.restartPolicy)" "Never"
}

c08_colour_manifest() {
    apply_text colour_manifest
    finished colour Succeeded
    expect "$(kubectl logs colour)" "blue"
}

c09_duo_manifest() {
    apply_text duo_manifest
    ready duo
    expect "$(field duo '.spec.containers[*].name')" "web helper"
    expect "$(kubectl exec duo -c helper -- wget -q -O - http://localhost | grep -c 'Welcome to nginx')" "2"
}

c10_init_manifest() {
    apply_text init_manifest
    ready web
    expect "$(field web .status.initContainerStatuses[0].name)" "wait"
    expect "$(field web .status.initContainerStatuses[0].state.terminated.reason)" "Completed"
}

c11_sidecar_manifest() {
    apply_text sidecar_manifest
    ready app
    expect "$(field app .spec.initContainers[0].name) $(field app .spec.initContainers[0].restartPolicy)" "helper Always"
    expect "$(field app .spec.containers[0].name)" "main"
}

c12_once_manifest() {
    apply_text once_manifest
    finished once Failed
    expect "$(field once .status.containerStatuses[0].restartCount)" "0"
}

c13_sized_manifest() {
    apply_text sized_manifest
    expect "$(field sized .spec.containers[0].resources.requests.cpu) $(field sized .spec.containers[0].resources.requests.memory) $(field sized .spec.containers[0].resources.limits.memory)" "50m 32Mi 64Mi"
}

c14_phase_of_done() {
    kubectl run done --image=busybox:1.38 --restart=Never -- true > /dev/null
    finished done Succeeded
    expect "$(phase_of_done)" "Succeeded"
}
