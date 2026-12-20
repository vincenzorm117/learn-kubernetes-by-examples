# Quiz 4: Services (lessons 038-046)
#
# Replace each todo with your own commands, then run: ./quiz 4
# Check just one challenge, such as number 3: ./quiz 4 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between the
# line cat <<'EOF' and the line EOF, in place of TODO. The check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Before each challenge that needs them, the check
# starts a deployment called web, whose two pods have the label app=web and
# serve a page saying "hello from" and the pod's name on port 80, and a pod
# called client, with busybox in it, to send requests from.

# 1. Write a ClusterIP service called web that sends port 80 to port 80 of
# the pods labelled app=web. (Lesson 038)
web_service_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. Make the same service, called web, with one kubectl expose command
# instead of a manifest. (Lesson 038)
expose_web() {
    todo
}

# 3. Print only the cluster IP of the service web. (Lesson 038)
web_ip() {
    todo
}

# 4. The service web also exists in the namespace learn-quiz-other. From the
# pod client, fetch its page with wget, and print it. (Lesson 039)
fetch_from_other_namespace() {
    todo
}

# 5. Print the IP addresses that the EndpointSlices of the service web hold,
# one per line. (Lesson 040)
endpoint_ips() {
    todo
}

# 6. Write a NodePort service called web-np that sends port 80 to port 80 of
# the pods labelled app=web, on node port 30080. (Lesson 041)
nodeport_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. Write a LoadBalancer service called web-lb for port 80 of the pods
# labelled app=web. (Lesson 042)
loadbalancer_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. Write a headless service called web-headless for port 80 of the pods
# labelled app=web. (Lesson 043)
headless_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. Write a service called db that is only an alias for the name
# web.quiz.svc.cluster.local. (Lesson 044)
alias_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. Forward port 8081 of this machine to the service web, print the page
# that http://localhost:8081 gives, and stop the forwarding. (Lesson 045)
forward_and_fetch() {
    todo
}

# 11. Write a network policy called web-from-frontend that lets only pods
# labelled role=frontend connect to the pods labelled app=web. (Lesson 046)
policy_manifest() {
    cat <<'EOF'
TODO
EOF
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Starts the deployment web and the pod client, in the namespace given, or
# the current one.
web_app() {
    kubectl apply ${1:+-n "$1"} -f - > /dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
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
          image: nginx:1.30-alpine
          command: ["sh", "-c", "echo \"hello from $(hostname)\" > /usr/share/nginx/html/index.html; exec nginx -g 'daemon off;'"]
YAML
    kubectl rollout status ${1:+-n "$1"} deployment/web --timeout=90s > /dev/null || fail "the deployment web did not start"
}

client_pod() {
    kubectl run client ${2:+--labels="$2"} --image=busybox:1.38 -- sh -c "trap 'exit 0' TERM; sleep 3600 & wait" > /dev/null
    [ -z "$1" ] || kubectl run "$1" --labels=role=frontend --image=busybox:1.38 -- sh -c "trap 'exit 0' TERM; sleep 3600 & wait" > /dev/null
    kubectl wait --for=condition=Ready pod --all --timeout=60s > /dev/null || fail "the client pod did not start"
}

# fetch POD URL: fetches a page from inside POD, trying a few times, as a new
# service takes a moment to start working.
fetch() {
    for attempt in 1 2 3 4 5; do
        kubectl exec "$1" -- wget -q -T 3 -O - "$2" 2>/dev/null && return 0
        sleep 1
    done
}

plain_service() {
    kubectl create service clusterip web ${1:+-n "$1"} --tcp=80:80 > /dev/null
}

c01_web_service_manifest() {
    web_app; client_pod
    apply_text web_service_manifest
    expect_contains "$(fetch client http://web)" "hello from web-"
}

c02_expose_web() {
    web_app; client_pod
    expose_web > /dev/null
    expect "$(kubectl get service web -o jsonpath='{.spec.ports[0].port}')" "80"
    expect_contains "$(fetch client http://web)" "hello from web-"
}

c03_web_ip() {
    web_app; plain_service
    expect "$(web_ip)" "$(kubectl get service web -o jsonpath='{.spec.clusterIP}')"
}

c04_fetch_from_other_namespace() {
    kubectl create namespace learn-quiz-other > /dev/null
    web_app learn-quiz-other; plain_service learn-quiz-other; client_pod
    expect_contains "$(fetch_from_other_namespace)" "hello from web-"
}

c05_endpoint_ips() {
    web_app; plain_service
    kubectl wait --for=jsonpath='{.endpoints[1].addresses[0]}' endpointslice -l kubernetes.io/service-name=web --timeout=30s > /dev/null
    expect "$(endpoint_ips | LC_ALL=C sort)" "$(kubectl get pods -l app=web -o jsonpath='{range .items[*]}{.status.podIP}{"\n"}{end}' | LC_ALL=C sort)"
}

c06_nodeport_manifest() {
    web_app
    apply_text nodeport_manifest
    expect "$(kubectl get service web-np -o jsonpath='{.spec.type} {.spec.ports[0].nodePort}')" "NodePort 30080"
    expect_contains "$(curl -s --retry 5 --retry-all-errors --retry-delay 1 http://localhost:30080)" "hello from web-"
}

c07_loadbalancer_manifest() {
    web_app
    apply_text loadbalancer_manifest
    expect "$(kubectl get service web-lb -o jsonpath='{.spec.type} {.spec.ports[0].port}')" "LoadBalancer 80"
    [ -n "$(kubectl get service web-lb -o jsonpath='{.spec.ports[0].nodePort}')" ] || fail "web-lb has no node port"
}

c08_headless_manifest() {
    web_app; client_pod
    apply_text headless_manifest
    expect "$(kubectl get service web-headless -o jsonpath='{.spec.clusterIP}')" "None"
    sleep 2
    answers=$(kubectl exec client -- nslookup web-headless.quiz.svc.cluster.local. | grep -c '^Address: [0-9.]*$')
    expect "$answers" "2"
}

c09_alias_manifest() {
    web_app; plain_service; client_pod
    apply_text alias_manifest
    expect "$(kubectl get service db -o jsonpath='{.spec.type} {.spec.externalName}')" "ExternalName web.quiz.svc.cluster.local"
    expect_contains "$(fetch client http://db)" "hello from web-"
}

c10_forward_and_fetch() {
    web_app; plain_service
    expect_contains "$(forward_and_fetch)" "hello from web-"
}

c11_policy_manifest() {
    web_app; plain_service; client_pod frontend
    apply_text policy_manifest
    sleep 2
    expect_contains "$(fetch frontend http://web)" "hello from web-"
    if kubectl exec client -- wget -q -T 3 -O - http://web > /dev/null 2>&1; then
        fail "the pod client, without role=frontend, could still connect"
    fi
}
