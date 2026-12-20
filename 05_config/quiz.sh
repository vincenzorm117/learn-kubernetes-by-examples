# Quiz 5: ConfigMaps and Secrets (lessons 047-054)
#
# Replace each todo with your own commands, then run: ./quiz 5
# Check just one challenge, such as number 3: ./quiz 5 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. Some challenges ask for a manifest instead: write its YAML between the
# line cat <<'EOF' and the line EOF, in place of TODO. The check applies it.
#
# The checks run in a namespace of their own, called quiz, which kubectl
# uses without being told, and in an empty folder of their own.

# 1. Make a ConfigMap called settings, with the keys colour (green) and size
# (large), with one kubectl command. (Lesson 047)
create_settings() {
    todo
}

# 2. Write a ConfigMap called settings, with the keys colour (green) and
# retries (5). (Lesson 047)
settings_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 3. The ConfigMap settings exists. Write a pod called show-colour that runs
# busybox:1.38 once (restartPolicy: Never) with the command
# ["sh", "-c", "echo $COLOUR"], where COLOUR comes from the key colour of
# settings. (Lesson 048)
colour_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 4. The ConfigMap settings exists. Write a pod called show-all that runs
# busybox:1.38 once with the command ["env"], and has every key of settings
# as an environment variable. (Lesson 048)
all_settings_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 5. The ConfigMap site exists, with the key index.html. Write a pod called
# web running nginx:1.30-alpine that serves it, by mounting site over
# /usr/share/nginx/html. (Lesson 049)
site_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 6. Make a Secret called login, with the keys username (admin) and
# password (hunter2), with one kubectl command. (Lesson 051)
create_login() {
    todo
}

# 7. Print the password in the Secret login, as plain text. (Lesson 051)
show_password() {
    todo
}

# 8. The Secret login exists. Write a pod called reader running
# busybox:1.38 with the command ["sleep", "3600"], that has the Secret's
# values as files in /etc/login. (Lesson 052)
secret_files_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 9. Write a pod called whoami that runs busybox:1.38 once with the command
# ["sh", "-c", "echo $MY_NAME on $MY_NODE"], where MY_NAME is the pod's
# own name and MY_NODE the name of its node, both from the downward API.
# (Lesson 053)
whoami_pod_manifest() {
    cat <<'EOF'
TODO
EOF
}

# 10. The current folder has a file app.conf. Make a ConfigMap called
# app-conf with one key, app.conf, holding the whole file. (Lesson 054)
configmap_from_file() {
    todo
}

# 11. The current folder has a file settings.env, with NAME=value lines.
# Make a ConfigMap called env-settings with one key for each line.
# (Lesson 054)
configmap_from_env_file() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Waits for a pod that runs once, and prints its output.
output_of() {
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$1" --timeout=60s > /dev/null ||
        fail "the pod $1 did not finish: $(kubectl get pod "$1" -o jsonpath='{.status.containerStatuses[0].state}')"
    kubectl logs "$1"
}

c01_create_settings() {
    create_settings > /dev/null
    expect "$(kubectl get configmap settings -o jsonpath='{.data.colour} {.data.size}')" "green large"
}

c02_settings_manifest() {
    apply_text settings_manifest
    expect "$(kubectl get configmap settings -o jsonpath='{.data.colour} {.data.retries}')" "green 5"
}

c03_colour_pod_manifest() {
    kubectl create configmap settings --from-literal=colour=green > /dev/null
    apply_text colour_pod_manifest
    expect "$(output_of show-colour)" "green"
}

c04_all_settings_pod_manifest() {
    kubectl create configmap settings --from-literal=colour=green --from-literal=size=large > /dev/null
    apply_text all_settings_pod_manifest
    text=$(output_of show-all)
    expect_contains "$text" "colour=green"
    expect_contains "$text" "size=large"
}

c05_site_pod_manifest() {
    kubectl create configmap site --from-literal=index.html='quiz page' > /dev/null
    apply_text site_pod_manifest
    kubectl wait --for=condition=Ready pod/web --timeout=60s > /dev/null || fail "the pod web did not start"
    expect "$(kubectl exec web -- wget -q -O - http://localhost/)" "quiz page"
}

c06_create_login() {
    create_login > /dev/null
    expect "$(kubectl get secret login -o jsonpath='{.data.username}' | base64 -d)" "admin"
    expect "$(kubectl get secret login -o jsonpath='{.data.password}' | base64 -d)" "hunter2"
}

c07_show_password() {
    kubectl create secret generic login --from-literal=password=hunter2 > /dev/null
    expect "$(show_password)" "hunter2"
}

c08_secret_files_pod_manifest() {
    kubectl create secret generic login --from-literal=username=admin --from-literal=password=hunter2 > /dev/null
    apply_text secret_files_pod_manifest
    kubectl wait --for=condition=Ready pod/reader --timeout=60s > /dev/null || fail "the pod reader did not start"
    expect "$(kubectl exec reader -- cat /etc/login/password)" "hunter2"
    expect "$(kubectl exec reader -- cat /etc/login/username)" "admin"
}

c09_whoami_pod_manifest() {
    apply_text whoami_pod_manifest
    text=$(output_of whoami)
    expect "$text" "whoami on $(kubectl get pod whoami -o jsonpath='{.spec.nodeName}')"
}

c10_configmap_from_file() {
    printf 'port=8080\nmode=fast\n' > app.conf
    configmap_from_file > /dev/null
    expect "$(kubectl get configmap app-conf -o jsonpath='{.data.app\.conf}')" "port=8080
mode=fast"
}

c11_configmap_from_env_file() {
    printf 'LOG_LEVEL=debug\nREGION=north\n' > settings.env
    configmap_from_env_file > /dev/null
    expect "$(kubectl get configmap env-settings -o jsonpath='{.data.LOG_LEVEL} {.data.REGION}')" "debug north"
}
