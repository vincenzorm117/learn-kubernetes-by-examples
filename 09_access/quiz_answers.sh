# Worked answers for quiz 9: Namespaces and access control
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Make a namespace named learn-quiz-team. (Lesson 074)
make_namespace() {
    kubectl create namespace learn-quiz-team
}

# 2. Print the names of the pods in the namespace kube-system, one per
# line, and nothing else. (Lessons 074 and 009)
system_pods() {
    kubectl get pods -n kube-system -o custom-columns=NAME:.metadata.name --no-headers
}

# 3. A manifest for a ResourceQuota named small that allows at most 1 pod
# in the current namespace. (Lesson 075)
small_quota_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: small
spec:
  hard:
    pods: "1"
EOF
}

# 4. A manifest for a LimitRange named defaults that gives each container
# in the current namespace a memory limit of 128Mi when it sets none.
# (Lesson 076)
defaults_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: LimitRange
metadata:
  name: defaults
spec:
  limits:
    - type: Container
      default:
        memory: 128Mi
EOF
}

# 5. Make a service account named robot. (Lesson 077)
make_robot() {
    kubectl create serviceaccount robot
}

# 6. A manifest for a Role named pod-reader that may get and list pods, and
# a RoleBinding named robot-reads-pods that gives it to the service account
# robot. Separate them with a line holding only ---. (Lesson 078)
pod_reader_manifest() {
    cat <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: robot-reads-pods
subjects:
  - kind: ServiceAccount
    name: robot
    namespace: quiz
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
EOF
}

# 7. Print yes or no: may the service account robot delete pods in the
# current namespace? (Lessons 077 and 078)
robot_may_delete() {
    kubectl auth can-i delete pods --as=system:serviceaccount:quiz:robot
}

# 8. A manifest for a ClusterRole named learn-quiz-node-reader that may get
# and list nodes, and a ClusterRoleBinding named learn-quiz-node-reader
# that gives it to the service account robot. (Lesson 079)
node_reader_manifest() {
    cat <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: learn-quiz-node-reader
rules:
  - apiGroups: [""]
    resources: ["nodes"]
    verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: learn-quiz-node-reader
subjects:
  - kind: ServiceAccount
    name: robot
    namespace: quiz
roleRef:
  kind: ClusterRole
  name: learn-quiz-node-reader
  apiGroup: rbac.authorization.k8s.io
EOF
}

# 9. A manifest for a pod named locked that runs busybox:1.38 with the
# command `sleep 3600`, as user 1000, with a read-only root filesystem.
# (Lesson 080)
locked_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: locked
spec:
  securityContext:
    runAsUser: 1000
  containers:
    - name: app
      image: busybox:1.38
      command: ["sleep", "3600"]
      securityContext:
        readOnlyRootFilesystem: true
EOF
}

# 10. Make the namespace quiz refuse pods that break the restricted Pod
# Security standard. (Lesson 081)
restrict_quiz() {
    kubectl label namespace quiz pod-security.kubernetes.io/enforce=restricted
}
