# Quiz 14: Troubleshooting (lessons 111-116)
#
# Replace each todo (or TODO) with your own answer, then run: ./quiz 14
# Check just one challenge, such as number 3: ./quiz 14 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. A challenge that asks for a manifest wants the YAML written between
# `cat <<'EOF'` and `EOF`, in place of TODO.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told, and they first break something for you to look
# into. Everything in it is removed after each check.

# 1. Print only the events that report a problem, for everything in the
# namespace. (Lesson 111)
warnings_only() {
    todo
}

# 2. The pod crashy keeps failing. Print only the exit code its container
# had the last time it ended. (Lesson 112)
last_exit_code() {
    todo
}

# 3. Print what the container of the pod crashy printed before it last
# failed. (Lesson 112)
previous_output() {
    todo
}

# 4. The pod typo cannot pull its image. Make it run nginx:1.30-alpine
# instead, without deleting it. (Lesson 113)
fix_typo() {
    todo
}

# 5. The pod picky is Pending. Print only the message of its PodScheduled
# condition, which says why. (Lesson 114)
why_pending() {
    todo
}

# 6. The pod web runs nginx in a container named web, and has no tools of
# its own that you may use. Print the output of `ps`, run in a busybox:1.38
# debug container that sees the processes of the container web. (Lesson 115)
debug_ps() {
    todo
}

# 7. The Deployment shop runs pods labelled app: shop and tier: front, which
# listen on port 80. Write a Service named shop, on port 80, that reaches
# them. (Lesson 116)
shop_service_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. The Service web has a mistake in its selector, so it reaches no pod.
# The pods it should reach are labelled app: web. Fix the Service.
# (Lesson 116)
fix_selector() {
    todo
}

# 9. Print the IP addresses of the endpoints of the Service web, one per
# line, and nothing else. (Lesson 116)
endpoint_addresses() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# A pod whose program prints a message and fails, again and again.
crashing_pod() {
    kubectl run crashy --image=busybox:1.38 -- sh -c 'echo "no settings found"; exit 4' > /dev/null
    kubectl wait --for=jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}'=4 pod/crashy --timeout=120s > /dev/null ||
        fail "the pod crashy did not fail as planned"
}

# A Deployment web of two nginx pods, and a client pod to send requests from.
web_and_client() {
    kubectl create deployment web --image=nginx:1.30-alpine --replicas=2 > /dev/null
    kubectl run client --image=busybox:1.38 -- sleep 3600 > /dev/null
    kubectl rollout status deployment/web --timeout=120s > /dev/null || fail "the Deployment web did not start"
    kubectl wait --for=condition=Ready pod/client --timeout=60s > /dev/null || fail "the pod client did not start"
}

c01_warnings_only() {
    kubectl run needs-settings --image=nginx:1.30-alpine \
        --overrides='{"spec":{"volumes":[{"name":"s","configMap":{"name":"missing"}}],"containers":[{"name":"needs-settings","image":"nginx:1.30-alpine","volumeMounts":[{"name":"s","mountPath":"/s"}]}]}}' > /dev/null
    sleep 5
    text=$(warnings_only)
    expect_contains "$text" "FailedMount"
    case "$text" in
        *Scheduled*) fail "expected only warnings, but got: $text" ;;
    esac
}

c02_last_exit_code() {
    crashing_pod
    expect "$(last_exit_code)" "4"
}

c03_previous_output() {
    crashing_pod
    expect "$(previous_output)" "no settings found"
}

c04_fix_typo() {
    kubectl run typo --image=nginx:1.30-alpinee > /dev/null
    uid=$(kubectl get pod typo -o jsonpath='{.metadata.uid}')
    fix_typo > /dev/null
    kubectl wait --for=condition=Ready pod/typo --timeout=60s > /dev/null || fail "the pod typo did not become ready"
    expect "$(kubectl get pod typo -o jsonpath='{.metadata.uid}')" "$uid"
}

c05_why_pending() {
    kubectl run picky --image=nginx:1.30-alpine --overrides='{"spec":{"nodeSelector":{"disktype":"ssd"}}}' > /dev/null
    kubectl wait --for=jsonpath='{.status.conditions[?(@.type=="PodScheduled")].reason}'=Unschedulable pod/picky --timeout=60s > /dev/null
    expect "$(why_pending)" "$(kubectl get pod picky -o jsonpath='{.status.conditions[?(@.type=="PodScheduled")].message}')"
}

c06_debug_ps() {
    kubectl run web --image=nginx:1.30-alpine > /dev/null
    kubectl wait --for=condition=Ready pod/web --timeout=60s > /dev/null || fail "the pod web did not start"
    text=$(debug_ps)
    if ! printf '%s\n' "$text" | grep -q 'nginx: master process'; then
        # Without -i the output is in the debug container's logs instead.
        sleep 3
        name=$(kubectl get pod web -o jsonpath='{.spec.ephemeralContainers[0].name}')
        [ -n "$name" ] || fail "no debug container was added to the pod web"
        text="$text
$(kubectl logs web -c "$name")"
    fi
    expect_contains "$text" "nginx: master process"
    expect_contains "$(kubectl get pod web -o jsonpath='{.spec.ephemeralContainers[0].targetContainerName}')" "web"
}

c07_shop_service_manifest() {
    cat > shop.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
spec:
  replicas: 2
  selector:
    matchLabels:
      app: shop
      tier: front
  template:
    metadata:
      labels:
        app: shop
        tier: front
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
EOF
    kubectl apply -f shop.yaml > /dev/null
    kubectl run client --image=busybox:1.38 -- sleep 3600 > /dev/null
    apply_text shop_service_manifest
    kubectl rollout status deployment/shop --timeout=120s > /dev/null || fail "the Deployment shop did not start"
    kubectl wait --for=condition=Ready pod/client --timeout=60s > /dev/null || fail "the pod client did not start"
    expect_contains "$(kubectl exec client -- wget -q -T 3 -O - http://shop 2>&1)" "Welcome to nginx"
}

c08_fix_selector() {
    web_and_client
    kubectl create service clusterip web --tcp=80:80 --dry-run=client -o yaml | sed 's/app: web/app: wbe/' | kubectl apply -f - > /dev/null
    fix_selector > /dev/null
    sleep 2
    expect_contains "$(kubectl exec client -- wget -q -T 3 -O - http://web 2>&1)" "Welcome to nginx"
}

c09_endpoint_addresses() {
    web_and_client
    kubectl expose deployment web --port=80 > /dev/null
    sleep 2
    expect "$(endpoint_addresses | LC_ALL=C sort)" "$(kubectl get pods -l app=web -o jsonpath='{range .items[*]}{.status.podIP}{"\n"}{end}' | LC_ALL=C sort)"
}
