# Quiz 6: Storage (lessons 055-061)
#
# Replace each todo with your own commands, then run: ./quiz 6
# Check just one challenge, such as number 3: ./quiz 6 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between the
# line cat <<'EOF' and the line EOF, in place of TODO. The check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told. Things outside any namespace must have names
# starting with learn-quiz.

# 1. Write a pod called pair with two busybox:1.38 containers that share an
# emptyDir volume, mounted at /work in both. The container maker runs
# ["sh", "-c", "echo made > /work/out.txt; sleep 3600"], and the container
# taker runs ["sleep", "3600"]. (Lesson 055)
pair_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 2. Write a PersistentVolumeClaim called data that asks for 50Mi, for one
# node at a time (ReadWriteOnce), from the default storage class.
# (Lesson 057)
claim_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The claim data exists. Write a pod called user running busybox:1.38
# with the command ["sleep", "3600"], with the claim mounted at /data.
# (Lesson 057)
pod_with_claim_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 4. Print only the name of the cluster's default storage class.
# (Lesson 058)
default_class() {
    todo
}

# 5. Write a StorageClass called learn-quiz-keep that uses the provisioner
# rancher.io/local-path, keeps volumes when their claims are deleted, and
# makes each volume only once a pod needs it. (Lessons 058 and 061)
keeping_class_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. Write a PersistentVolume called learn-quiz-pv of 20Mi, ReadWriteOnce,
# with no storage class, for the folder /tmp/learn-quiz-pv of a node
# (hostPath). (Lesson 059)
volume_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 7. The headless service store exists. Write a StatefulSet called store,
# with 2 pods labelled app=store, running busybox:1.38 with the command
# ["sleep", "3600"], each with a claim of its own, from a template called
# data asking for 20Mi, mounted at /data. (Lesson 060)
statefulset_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 8. The claim data is bound to a volume. Print only the reclaim policy of
# that volume. (Lesson 061)
volume_policy() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Makes the claim data and a pod using it, so that the claim is bound.
bound_claim() {
    kubectl apply -f - > /dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 20Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: holder
spec:
  containers:
    - name: busybox
      image: busybox:1.38
      command: ["sleep", "3600"]
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: data
YAML
    kubectl wait --for=condition=Ready pod/holder --timeout=60s > /dev/null || fail "the pod using the claim did not start"
}

c01_pair_pod_manifest() {
    apply_text pair_pod_manifest
    kubectl wait --for=condition=Ready pod/pair --timeout=60s > /dev/null || fail "the pod pair did not start"
    sleep 1
    expect "$(kubectl exec pair -c taker -- cat /work/out.txt)" "made"
}

c02_claim_manifest() {
    apply_text claim_manifest
    expect "$(kubectl get pvc data -o jsonpath='{.spec.resources.requests.storage} {.spec.accessModes[0]} {.spec.storageClassName}')" "50Mi ReadWriteOnce standard"
}

c03_pod_with_claim_manifest() {
    kubectl apply -f - > /dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 20Mi
YAML
    apply_text pod_with_claim_manifest
    kubectl wait --for=condition=Ready pod/user --timeout=60s > /dev/null || fail "the pod user did not start"
    expect "$(kubectl get pvc data -o jsonpath='{.status.phase}')" "Bound"
    kubectl exec user -- touch /data/test || fail "/data is not writable"
}

c04_default_class() {
    expect "$(default_class)" "standard"
}

c05_keeping_class_manifest() {
    apply_text keeping_class_manifest
    expect "$(kubectl get storageclass learn-quiz-keep -o jsonpath='{.provisioner} {.reclaimPolicy} {.volumeBindingMode}')" "rancher.io/local-path Retain WaitForFirstConsumer"
}

c06_volume_manifest() {
    apply_text volume_manifest
    expect "$(kubectl get pv learn-quiz-pv -o jsonpath='{.spec.capacity.storage} {.spec.accessModes[0]} {.spec.hostPath.path}')" "20Mi ReadWriteOnce /tmp/learn-quiz-pv"
    expect "$(kubectl get pv learn-quiz-pv -o jsonpath='{.spec.storageClassName}')" ""
    expect "$(kubectl get pv learn-quiz-pv -o jsonpath='{.status.phase}')" "Available"
}

c07_statefulset_manifest() {
    kubectl create service clusterip store --clusterip=None > /dev/null
    apply_text statefulset_manifest
    kubectl rollout status statefulset/store --timeout=90s > /dev/null || fail "the StatefulSet store did not start"
    expect "$(kubectl get pvc data-store-0 data-store-1 -o jsonpath='{.items[*].status.phase}')" "Bound Bound"
    expect "$(kubectl get pvc data-store-0 -o jsonpath='{.spec.resources.requests.storage}')" "20Mi"
    kubectl exec store-1 -- touch /data/test || fail "/data is not writable in store-1"
}

c08_volume_policy() {
    bound_claim
    expect "$(volume_policy)" "Delete"
}
