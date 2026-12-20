# Quiz 11: Helm (lessons 088-093)
#
# Replace each todo with your own commands, then run: ./quiz 11
# Check just one challenge, such as number 3: ./quiz 11 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. The checks run in an empty folder, in a namespace of their own
# called quiz, which kubectl and helm use without being told.
#
# Some challenges ask for a file, such as a template. Write its lines
# between cat <<'EOF' and EOF, in place of TODO, and the check saves it in
# the chart. Most challenges use the chart app/, which the check makes: it
# is the chart hello from lesson 089, with replicas, image and
# service.enabled settings, and is listed below the line.

# 1. Write the Chart.yaml for a chart named quiz-app, whose own version is
# 1.2.3 and whose appVersion is "2.0". (Lesson 088)
chart_yaml() {
    cat <<'EOF'
TODO
EOF
}

# 2. Write a template for a ConfigMap named after the release followed by
# -settings (demo-settings for the release demo). It holds one key, color,
# set to the value color, or to blue when that value is not given.
# (Lessons 088 and 089)
configmap_template() {
    cat <<'EOF'
TODO
EOF
}

# 3. Write a values file for the chart app/ that sets replicas to 3 and
# turns the service on (service.enabled). (Lesson 089)
prod_values() {
    cat <<'EOF'
TODO
EOF
}

# 4. Print the chart app/ as it would be rendered for a release named demo,
# with replicas set to 2, without installing it. (Lesson 089)
render_two() {
    todo
}

# 5. Install the chart app/ as a release named demo, with replicas set to
# 2, and wait until it is ready. (Lesson 090)
install_demo() {
    todo
}

# 6. Print only the values that were given when the release demo was
# installed. (Lesson 090)
demo_values() {
    todo
}

# 7. Upgrade the release demo to 3 replicas, and wait until it is ready.
# (Lesson 091)
upgrade_demo() {
    todo
}

# 8. Roll the release demo back to revision 1, and wait until it is ready.
# (Lesson 091)
rollback_demo() {
    todo
}

# 9. Remove the release demo and everything it made. (Lesson 090)
uninstall_demo() {
    todo
}

# 10. Pack the chart app/ into a .tgz file in the current folder.
# (Lesson 093)
package_app() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

# Makes the chart app/ (named hello, version 0.1.0).
make_chart() {
    mkdir -p app/templates
    cat > app/Chart.yaml <<'EOF'
apiVersion: v2
name: hello
version: 0.1.0
appVersion: "1.30"
EOF
    cat > app/values.yaml <<'EOF'
replicas: 1
image: nginx:1.30-alpine
service:
  enabled: false
EOF
    cat > app/templates/deployment.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-hello
spec:
  replicas: {{ .Values.replicas }}
  selector:
    matchLabels:
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
        - name: nginx
          image: {{ .Values.image }}
EOF
    cat > app/templates/service.yaml <<'EOF'
{{- if .Values.service.enabled }}
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-hello
spec:
  selector:
    app.kubernetes.io/instance: {{ .Release.Name }}
  ports:
    - port: 80
{{- end }}
EOF
}

# The release demo, installed with replicas=2, for the later challenges.
installed_demo() {
    make_chart
    helm install demo app --set replicas=2 --wait --timeout 60s > /dev/null || fail "could not install demo for the check"
}

replicas_of_demo() {
    kubectl get deployment demo-hello -o jsonpath='{.spec.replicas}'
}

revision_of_demo() {
    helm list --filter '^demo$' -o yaml | sed -n 's/^ *revision: "*\([0-9]*\)"*$/\1/p'
}

c01_chart_yaml() {
    mkdir -p quiz-app/templates
    printf 'apiVersion: v1\nkind: ConfigMap\nmetadata:\n  name: {{ .Release.Name }}\n' > quiz-app/templates/configmap.yaml
    text_of chart_yaml > quiz-app/Chart.yaml
    helm lint quiz-app > lint.txt 2>&1 || fail "$(cat lint.txt)"
    out=$(helm show chart quiz-app)
    expect_contains "$out" "name: quiz-app"
    expect_contains "$out" "version: 1.2.3"
    expect_contains "$out" "appVersion: "
    expect_contains "$out" "2.0"
}

c02_configmap_template() {
    make_chart
    text_of configmap_template > app/templates/configmap.yaml
    out=$(helm template demo app --show-only templates/configmap.yaml --set color=red) || fail "helm template failed"
    expect_contains "$out" "name: demo-settings"
    expect "$(printf '%s\n' "$out" | grep 'color:' | tr -d ' "')" "color:red"
    out=$(helm template demo app --show-only templates/configmap.yaml) || fail "helm template failed"
    expect "$(printf '%s\n' "$out" | grep 'color:' | tr -d ' "')" "color:blue"
}

c03_prod_values() {
    make_chart
    text_of prod_values > prod-values.yaml
    out=$(helm template demo app -f prod-values.yaml) || fail "helm template failed"
    expect_contains "$out" "replicas: 3"
    expect_contains "$out" "kind: Service"
}

c04_render_two() {
    make_chart
    out=$(render_two)
    expect_contains "$out" "name: demo-hello"
    expect_contains "$out" "replicas: 2"
    expect "$(helm list -q)" ""
}

c05_install_demo() {
    make_chart
    install_demo > /dev/null
    expect "$(helm status demo -o json | grep -o '"status":"[a-z]*"' | head -n 1)" '"status":"deployed"'
    expect "$(kubectl get deployment demo-hello -o jsonpath='{.status.readyReplicas}')" "2"
}

c06_demo_values() {
    installed_demo
    out=$(demo_values)
    expect_contains "$out" "replicas: 2"
    case "$out" in *image*) fail "expected only the values given at install time, not all of them" ;; esac
}

c07_upgrade_demo() {
    installed_demo
    upgrade_demo > /dev/null
    expect "$(revision_of_demo)" "2"
    expect "$(kubectl get deployment demo-hello -o jsonpath='{.status.readyReplicas}')" "3"
}

c08_rollback_demo() {
    installed_demo
    helm upgrade demo app --set replicas=3 --wait --timeout 60s > /dev/null || fail "could not upgrade demo for the check"
    rollback_demo > /dev/null
    expect "$(revision_of_demo)" "3"
    expect "$(replicas_of_demo)" "2"
}

c09_uninstall_demo() {
    installed_demo
    uninstall_demo > /dev/null
    expect "$(helm list -q)" ""
    expect "$(kubectl get deployments -o name)" ""
}

c10_package_app() {
    make_chart
    package_app > /dev/null
    [ -f hello-0.1.0.tgz ] || fail "there is no hello-0.1.0.tgz in the current folder"
}
