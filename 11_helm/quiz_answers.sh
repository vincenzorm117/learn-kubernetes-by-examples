# Worked answers for quiz 11: Helm
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Write the Chart.yaml for a chart named quiz-app, whose own version is
# 1.2.3 and whose appVersion is "2.0". (Lesson 088)
chart_yaml() {
    cat <<'EOF'
apiVersion: v2
name: quiz-app
version: 1.2.3
appVersion: "2.0"
EOF
}

# 2. Write a template for a ConfigMap named after the release followed by
# -settings (demo-settings for the release demo). It holds one key, color,
# set to the value color, or to blue when that value is not given.
# (Lessons 088 and 089)
configmap_template() {
    cat <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-settings
data:
  color: {{ .Values.color | default "blue" | quote }}
EOF
}

# 3. Write a values file for the chart app/ that sets replicas to 3 and
# turns the service on (service.enabled). (Lesson 089)
prod_values() {
    cat <<'EOF'
replicas: 3
service:
  enabled: true
EOF
}

# 4. Print the chart app/ as it would be rendered for a release named demo,
# with replicas set to 2, without installing it. (Lesson 089)
render_two() {
    helm template demo app --set replicas=2
}

# 5. Install the chart app/ as a release named demo, with replicas set to
# 2, and wait until it is ready. (Lesson 090)
install_demo() {
    helm install demo app --set replicas=2 --wait --timeout 60s
}

# 6. Print only the values that were given when the release demo was
# installed. (Lesson 090)
demo_values() {
    helm get values demo
}

# 7. Upgrade the release demo to 3 replicas, and wait until it is ready.
# (Lesson 091)
upgrade_demo() {
    helm upgrade demo app --set replicas=3 --wait --timeout 60s
}

# 8. Roll the release demo back to revision 1, and wait until it is ready.
# (Lesson 091)
rollback_demo() {
    helm rollback demo 1 --wait --timeout 60s
}

# 9. Remove the release demo and everything it made. (Lesson 090)
uninstall_demo() {
    helm uninstall demo
}

# 10. Pack the chart app/ into a .tgz file in the current folder.
# (Lesson 093)
package_app() {
    helm package app
}
