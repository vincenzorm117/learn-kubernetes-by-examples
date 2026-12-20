# Worked answers for quiz 8: Scheduling
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Give the node k8s-learn-worker the label tier=frontend. (Lesson 068)
label_worker() {
    kubectl label node k8s-learn-worker tier=frontend
}

# 2. The node k8s-learn-worker has the label tier=frontend. Remove it.
# (Lesson 068)
unlabel_worker() {
    kubectl label node k8s-learn-worker tier-
}

# 3. A manifest for a pod named fast that runs nginx:1.30-alpine, only on
# nodes with the label disk=ssd. (Lesson 068)
fast_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: fast
spec:
  nodeSelector:
    disk: ssd
  containers:
    - name: nginx
      image: nginx:1.30-alpine
EOF
}

# 4. A manifest for a pod named pinned that runs nginx:1.30-alpine, which
# must run on the node k8s-learn-worker2. Use required node affinity on the
# label kubernetes.io/hostname, not a nodeSelector. (Lesson 069)
pinned_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: pinned
spec:
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
          - matchExpressions:
              - key: kubernetes.io/hostname
                operator: In
                values: ["k8s-learn-worker2"]
  containers:
    - name: nginx
      image: nginx:1.30-alpine
EOF
}

# 5. A manifest for a Deployment named apart, with 2 replicas of
# nginx:1.30-alpine labelled app=apart, whose pods must never share a
# node. (Lesson 070)
apart_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: apart
spec:
  replicas: 2
  selector:
    matchLabels:
      app: apart
  template:
    metadata:
      labels:
        app: apart
    spec:
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: apart
              topologyKey: kubernetes.io/hostname
      containers:
        - name: nginx
          image: nginx:1.30-alpine
EOF
}

# 6. Put the taint team=blue:NoSchedule on the node k8s-learn-worker2.
# (Lesson 071)
taint_worker2() {
    kubectl taint node k8s-learn-worker2 team=blue:NoSchedule
}

# 7. A manifest for a pod named tolerant that runs nginx:1.30-alpine on the
# node k8s-learn-worker2, which has the taint team=blue:NoSchedule.
# (Lesson 071)
tolerant_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tolerant
spec:
  nodeSelector:
    kubernetes.io/hostname: k8s-learn-worker2
  tolerations:
    - key: team
      operator: Equal
      value: blue
      effect: NoSchedule
  containers:
    - name: nginx
      image: nginx:1.30-alpine
EOF
}

# 8. A manifest for a Deployment named even, with 4 replicas of
# nginx:1.30-alpine labelled app=even, spread over the nodes so that no
# node has more than 1 pod more than another. Leave out the nodes whose
# taints these pods do not tolerate. (Lesson 072)
even_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: even
spec:
  replicas: 4
  selector:
    matchLabels:
      app: even
  template:
    metadata:
      labels:
        app: even
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          nodeTaintsPolicy: Honor
          labelSelector:
            matchLabels:
              app: even
      containers:
        - name: nginx
          image: nginx:1.30-alpine
EOF
}

# 9. A manifest with a PriorityClass named learn-quiz-urgent, with the
# value 5000, and a pod named urgent that runs nginx:1.30-alpine with that
# priority. Separate the two with a line holding only ---. (Lesson 073)
urgent_manifest() {
    cat <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: learn-quiz-urgent
value: 5000
---
apiVersion: v1
kind: Pod
metadata:
  name: urgent
spec:
  priorityClassName: learn-quiz-urgent
  containers:
    - name: nginx
      image: nginx:1.30-alpine
EOF
}
