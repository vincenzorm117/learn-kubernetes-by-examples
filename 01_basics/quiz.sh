# Quiz 1: Getting started (lessons 001-011)
#
# Replace each todo with your own commands, then run: ./quiz 1
# Check just one challenge, such as number 3: ./quiz 1 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. "$1" is the first value the check hands to the function, where a
# challenge mentions one.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told; lesson 074 explains namespaces. Everything in it
# is removed after each check.

# 1. Print the name of the cluster (the context) kubectl is using.
# (Lesson 001)
current_context() {
    todo
}

# 2. Print the names of the nodes, one per line, and nothing else.
# (Lessons 002 and 009)
node_names() {
    todo
}

# 3. Start a pod named web that runs nginx:1.30-alpine. (Lesson 003)
start_web() {
    todo
}

# 4. Start a pod named web that runs nginx:1.30-alpine, and do not finish
# until it is ready. (Lesson 004)
start_web_and_wait() {
    todo
}

# 5. The pod talker has printed three lines and finished. Print only the
# last two. (Lesson 006)
last_two_lines() {
    todo
}

# 6. The pod web is running. Print the output of `cat /etc/os-release`, run
# inside it. (Lesson 007)
os_release_in_web() {
    todo
}

# 7. Print hello from a one-off busybox:1.38 pod, which must be gone
# afterwards. (Lesson 008)
hello_once() {
    todo
}

# 8. Print only the IP address of the pod web. (Lesson 009)
web_ip() {
    todo
}

# 9. Print only the name of the node that the pod web runs on. (Lesson 009)
web_node() {
    todo
}

# 10. Print only the names of all the pods, one per line, without the pod/
# that -o name puts in front. (Lesson 009)
pod_names() {
    todo
}

# 11. Print the description of the field pod.spec.containers.imagePullPolicy
# that the cluster has built in. (Lesson 010)
explain_pull_policy() {
    todo
}

# 12. Print the YAML for a pod named draft that runs busybox:1.38, without
# making the pod. (Lesson 011)
draft_yaml() {
    todo
}

# 13. Delete the pod web. (Lesson 003)
delete_web() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Starts the pod web, for the challenges that need one.
web_pod() {
    kubectl run web --image=nginx:1.30-alpine > /dev/null
    kubectl wait --for=condition=Ready pod/web --timeout=60s > /dev/null || fail "the pod web did not start"
}

c01_current_context() {
    expect "$(current_context)" "kind-k8s-learn"
}

c02_node_names() {
    expect "$(node_names | LC_ALL=C sort)" "k8s-learn-control-plane
k8s-learn-worker
k8s-learn-worker2"
}

c03_start_web() {
    start_web > /dev/null
    kubectl wait --for=condition=Ready pod/web --timeout=60s > /dev/null || fail "the pod web did not become ready"
    expect "$(kubectl get pod web -o jsonpath='{.spec.containers[0].image}')" "nginx:1.30-alpine"
}

c04_start_web_and_wait() {
    start_web_and_wait > /dev/null
    expect "$(kubectl get pod web -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')" "True"
}

c05_last_two_lines() {
    kubectl run talker --image=busybox:1.38 --restart=Never -- sh -c 'echo one; echo two; echo three' > /dev/null
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/talker --timeout=60s > /dev/null || fail "the pod talker did not finish"
    expect "$(last_two_lines)" "two
three"
}

c06_os_release_in_web() {
    web_pod
    expect "$(os_release_in_web)" "$(kubectl exec web -- cat /etc/os-release)"
}

c07_hello_once() {
    expect_contains "$(hello_once)" "hello"
    sleep 1
    expect "$(kubectl get pods -o name)" ""
}

c08_web_ip() {
    web_pod
    expect "$(web_ip)" "$(kubectl get pod web -o jsonpath='{.status.podIP}')"
}

c09_web_node() {
    web_pod
    expect "$(web_node)" "$(kubectl get pod web -o jsonpath='{.spec.nodeName}')"
}

c10_pod_names() {
    kubectl run one --image=nginx:1.30-alpine > /dev/null
    kubectl run two --image=nginx:1.30-alpine > /dev/null
    expect "$(pod_names | LC_ALL=C sort)" "one
two"
}

c11_explain_pull_policy() {
    text=$(explain_pull_policy)
    expect_contains "$text" "imagePullPolicy"
    expect_contains "$text" "IfNotPresent"
}

c12_draft_yaml() {
    text=$(draft_yaml)
    expect_contains "$text" "kind: Pod"
    expect_contains "$text" "name: draft"
    expect_contains "$text" "image: busybox:1.38"
    expect "$(kubectl get pods -o name)" ""
}

c13_delete_web() {
    web_pod
    delete_web > /dev/null
    expect "$(kubectl get pods -o name)" ""
}
