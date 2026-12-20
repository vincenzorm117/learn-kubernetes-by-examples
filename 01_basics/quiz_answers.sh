# Worked answers for quiz 1: Getting started
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Print the name of the cluster (the context) kubectl is using.
# (Lesson 001)
current_context() {
    kubectl config current-context
}

# 2. Print the names of the nodes, one per line, and nothing else.
# (Lessons 002 and 009)
node_names() {
    kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}'
}

# 3. Start a pod named web that runs nginx:1.30-alpine. (Lesson 003)
start_web() {
    kubectl run web --image=nginx:1.30-alpine
}

# 4. Start a pod named web that runs nginx:1.30-alpine, and do not finish
# until it is ready. (Lesson 004)
start_web_and_wait() {
    kubectl run web --image=nginx:1.30-alpine
    kubectl wait --for=condition=Ready pod/web --timeout=60s
}

# 5. The pod talker has printed three lines and finished. Print only the
# last two. (Lesson 006)
last_two_lines() {
    kubectl logs talker --tail=2
}

# 6. The pod web is running. Print the output of `cat /etc/os-release`, run
# inside it. (Lesson 007)
os_release_in_web() {
    kubectl exec web -- cat /etc/os-release
}

# 7. Print hello from a one-off busybox:1.38 pod, which must be gone
# afterwards. (Lesson 008)
hello_once() {
    kubectl run hello --image=busybox:1.38 --rm -i -q --restart=Never -- sh -c 'sleep 1; echo hello'
}

# 8. Print only the IP address of the pod web. (Lesson 009)
web_ip() {
    kubectl get pod web -o jsonpath='{.status.podIP}'
}

# 9. Print only the name of the node that the pod web runs on. (Lesson 009)
web_node() {
    kubectl get pod web -o jsonpath='{.spec.nodeName}'
}

# 10. Print only the names of all the pods, one per line, without the pod/
# that -o name puts in front. (Lesson 009)
pod_names() {
    # custom-columns with --no-headers is another way.
    kubectl get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}'
}

# 11. Print the description of the field pod.spec.containers.imagePullPolicy
# that the cluster has built in. (Lesson 010)
explain_pull_policy() {
    kubectl explain pod.spec.containers.imagePullPolicy
}

# 12. Print the YAML for a pod named draft that runs busybox:1.38, without
# making the pod. (Lesson 011)
draft_yaml() {
    kubectl run draft --image=busybox:1.38 --dry-run=client -o yaml
}

# 13. Delete the pod web. (Lesson 003)
delete_web() {
    kubectl delete pod web
}
