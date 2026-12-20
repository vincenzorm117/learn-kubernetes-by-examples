# Worked answers for quiz 6: Storage
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Write a pod called pair with two busybox:1.38 containers that share an
# emptyDir volume, mounted at /work in both. The container maker runs
# ["sh", "-c", "echo made > /work/out.txt; sleep 3600"], and the container
# taker runs ["sleep", "3600"]. (Lesson 055)
pair_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: pair
spec:
  containers:
    - name: maker
      image: busybox:1.38
      command: ["sh", "-c", "echo made > /work/out.txt; sleep 3600"]
      volumeMounts:
        - name: work
          mountPath: /work
    - name: taker
      image: busybox:1.38
      command: ["sleep", "3600"]
      volumeMounts:
        - name: work
          mountPath: /work
  volumes:
    - name: work
      emptyDir: {}
EOF
}

# 2. Write a PersistentVolumeClaim called data that asks for 50Mi, for one
# node at a time (ReadWriteOnce), from the default storage class.
# (Lesson 057)
claim_manifest() {
    # Leaving out storageClassName picks the default class.
    cat <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 50Mi
EOF
}

# 3. The claim data exists. Write a pod called user running busybox:1.38
# with the command ["sleep", "3600"], with the claim mounted at /data.
# (Lesson 057)
pod_with_claim_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: user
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
EOF
}

# 4. Print only the name of the cluster's default storage class.
# (Lesson 058)
default_class() {
    # The default class carries this annotation; the dots in its name must be
    # written \. in jsonpath.
    kubectl get storageclass -o jsonpath='{.items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")].metadata.name}'
}

# 5. Write a StorageClass called learn-quiz-keep that uses the provisioner
# rancher.io/local-path, keeps volumes when their claims are deleted, and
# makes each volume only once a pod needs it. (Lessons 058 and 061)
keeping_class_manifest() {
    cat <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: learn-quiz-keep
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
EOF
}

# 6. Write a PersistentVolume called learn-quiz-pv of 20Mi, ReadWriteOnce,
# with no storage class, for the folder /tmp/learn-quiz-pv of a node
# (hostPath). (Lesson 059)
volume_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: learn-quiz-pv
spec:
  capacity:
    storage: 20Mi
  accessModes: ["ReadWriteOnce"]
  storageClassName: ""
  hostPath:
    path: /tmp/learn-quiz-pv
EOF
}

# 7. The headless service store exists. Write a StatefulSet called store,
# with 2 pods labelled app=store, running busybox:1.38 with the command
# ["sleep", "3600"], each with a claim of its own, from a template called
# data asking for 20Mi, mounted at /data. (Lesson 060)
statefulset_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: store
spec:
  serviceName: store
  replicas: 2
  selector:
    matchLabels:
      app: store
  template:
    metadata:
      labels:
        app: store
    spec:
      containers:
        - name: busybox
          image: busybox:1.38
          command: ["sleep", "3600"]
          volumeMounts:
            - name: data
              mountPath: /data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 20Mi
EOF
}

# 8. The claim data is bound to a volume. Print only the reclaim policy of
# that volume. (Lesson 061)
volume_policy() {
    volume=$(kubectl get pvc data -o jsonpath='{.spec.volumeName}')
    kubectl get pv "$volume" -o jsonpath='{.spec.persistentVolumeReclaimPolicy}'
}
