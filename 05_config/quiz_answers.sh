# Worked answers for quiz 5: ConfigMaps and Secrets
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Make a ConfigMap called settings, with the keys colour (green) and size
# (large), with one kubectl command. (Lesson 047)
create_settings() {
    kubectl create configmap settings --from-literal=colour=green --from-literal=size=large
}

# 2. Write a ConfigMap called settings, with the keys colour (green) and
# retries (5). (Lesson 047)
settings_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: settings
data:
  colour: green
  retries: "5"
EOF
}

# 3. The ConfigMap settings exists. Write a pod called show-colour that runs
# busybox:1.38 once (restartPolicy: Never) with the command
# ["sh", "-c", "echo $COLOUR"], where COLOUR comes from the key colour of
# settings. (Lesson 048)
colour_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: show-colour
spec:
  restartPolicy: Never
  containers:
    - name: busybox
      image: busybox:1.38
      command: ["sh", "-c", "echo $COLOUR"]
      env:
        - name: COLOUR
          valueFrom:
            configMapKeyRef:
              name: settings
              key: colour
EOF
}

# 4. The ConfigMap settings exists. Write a pod called show-all that runs
# busybox:1.38 once with the command ["env"], and has every key of settings
# as an environment variable. (Lesson 048)
all_settings_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: show-all
spec:
  restartPolicy: Never
  containers:
    - name: busybox
      image: busybox:1.38
      command: ["env"]
      envFrom:
        - configMapRef:
            name: settings
EOF
}

# 5. The ConfigMap site exists, with the key index.html. Write a pod called
# web running nginx:1.30-alpine that serves it, by mounting site over
# /usr/share/nginx/html. (Lesson 049)
site_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: nginx
      image: nginx:1.30-alpine
      volumeMounts:
        - name: pages
          mountPath: /usr/share/nginx/html
  volumes:
    - name: pages
      configMap:
        name: site
EOF
}

# 6. Make a Secret called login, with the keys username (admin) and
# password (hunter2), with one kubectl command. (Lesson 051)
create_login() {
    kubectl create secret generic login --from-literal=username=admin --from-literal=password=hunter2
}

# 7. Print the password in the Secret login, as plain text. (Lesson 051)
show_password() {
    kubectl get secret login -o jsonpath='{.data.password}' | base64 -d
}

# 8. The Secret login exists. Write a pod called reader running
# busybox:1.38 with the command ["sleep", "3600"], that has the Secret's
# values as files in /etc/login. (Lesson 052)
secret_files_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: reader
spec:
  containers:
    - name: busybox
      image: busybox:1.38
      command: ["sleep", "3600"]
      volumeMounts:
        - name: login
          mountPath: /etc/login
          readOnly: true
  volumes:
    - name: login
      secret:
        secretName: login
EOF
}

# 9. Write a pod called whoami that runs busybox:1.38 once with the command
# ["sh", "-c", "echo $MY_NAME on $MY_NODE"], where MY_NAME is the pod's
# own name and MY_NODE the name of its node, both from the downward API.
# (Lesson 053)
whoami_pod_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: whoami
spec:
  restartPolicy: Never
  containers:
    - name: busybox
      image: busybox:1.38
      command: ["sh", "-c", "echo $MY_NAME on $MY_NODE"]
      env:
        - name: MY_NAME
          valueFrom:
            fieldRef:
              fieldPath: metadata.name
        - name: MY_NODE
          valueFrom:
            fieldRef:
              fieldPath: spec.nodeName
EOF
}

# 10. The current folder has a file app.conf. Make a ConfigMap called
# app-conf with one key, app.conf, holding the whole file. (Lesson 054)
configmap_from_file() {
    kubectl create configmap app-conf --from-file=app.conf
}

# 11. The current folder has a file settings.env, with NAME=value lines.
# Make a ConfigMap called env-settings with one key for each line.
# (Lesson 054)
configmap_from_env_file() {
    kubectl create configmap env-settings --from-env-file=settings.env
}
