# Quiz 13: Popular add-ons with Helm (lessons 103-110)
#
# Replace each todo with your own commands, then run: ./quiz 13
# Check just one challenge, such as number 3: ./quiz 13 3
# Worked answers: quiz_answers.sh, next to this file
#
# Each challenge is a shell function. When the check calls it, the commands
# between { and } run, and the check looks at what they print or what they
# did. The checks run in the namespace quiz, which kubectl and helm use
# without being told, and which is emptied after each check.
#
# Most challenges here ask for a file: a manifest, or a values file for a
# chart. Write its lines between `cat <<'EOF'` and `EOF`, in place of TODO.
#
# Some checks install a chart first (the Gateway API types, cert-manager),
# so they take a minute, and they need the internet, as the lessons did.

# 1. Write an Ingress named shop, for the ingress class traefik, that sends
# every request for the host shop.example to port 80 of the Service shop.
# (Lesson 103)
shop_ingress() {
    cat <<'EOF'
TODO
EOF
}

# 2. Write an Ingress named app, for the ingress class traefik, for the host
# app.example: requests under /api go to port 8080 of the Service api, and
# all others to port 80 of the Service web. (Lesson 104)
app_ingress() {
    cat <<'EOF'
TODO
EOF
}

# 3. Write a values file for the Traefik chart (43.3.0) that makes its
# Service a NodePort, with the web entrypoint on node port 30080.
# (Lesson 103)
traefik_values() {
    cat <<'EOF'
TODO
EOF
}

# 4. Write an HTTPRoute named docs that attaches to the Gateway
# traefik-gateway, and sends requests for the host docs.example whose path
# starts with /guide to port 80 of the Service docs. (Lesson 105)
docs_route() {
    cat <<'EOF'
TODO
EOF
}

# 5. Write a cert-manager Certificate named site, for the names site.example
# and www.site.example, stored in the Secret site-tls, and signed by the
# ClusterIssuer learn-quiz-selfsigned. (Lesson 106)
site_certificate() {
    cat <<'EOF'
TODO
EOF
}

# 6. Write a HorizontalPodAutoscaler named web for the Deployment web, which
# keeps between 2 and 5 pods, aiming at 70% average CPU use. (Lesson 108)
web_autoscaler() {
    cat <<'EOF'
TODO
EOF
}

# 7. A Service named hello, on port 80, serves a page at /. Print that page,
# fetched through the API server's proxy. The Service is in the namespace
# quiz. (Lesson 109)
hello_page() {
    todo
}

# 8. The Secret grafana holds Grafana's password under the key
# admin-password. Print the password as plain text. (Lesson 110)
grafana_password() {
    todo
}

# ---------------------------------------------------------------------------
# The checks for your answers. There is nothing to change below.
# ---------------------------------------------------------------------------

c01_shop_ingress() {
    apply_text shop_ingress
    expect "$(kubectl get ingress shop -o jsonpath='{.spec.ingressClassName}')" "traefik"
    expect "$(kubectl get ingress shop -o jsonpath='{.spec.rules[0].host}')" "shop.example"
    expect "$(kubectl get ingress shop -o jsonpath='{.spec.rules[0].http.paths[0].path} {.spec.rules[0].http.paths[0].backend.service.name} {.spec.rules[0].http.paths[0].backend.service.port.number}')" "/ shop 80"
}

c02_app_ingress() {
    apply_text app_ingress
    expect "$(kubectl get ingress app -o jsonpath='{.spec.ingressClassName} {.spec.rules[0].host}')" "traefik app.example"
    paths=$(kubectl get ingress app -o jsonpath='{range .spec.rules[0].http.paths[*]}{.path} {.backend.service.name} {.backend.service.port.number}{"\n"}{end}' | LC_ALL=C sort)
    expect "$paths" "/ web 80
/api api 8080"
}

c03_traefik_values() {
    text_of traefik_values > values.yaml
    helm template traefik oci://ghcr.io/traefik/helm/traefik --version 43.3.0 --values values.yaml > rendered.yaml 2> errors.txt ||
        fail "$(cat errors.txt)"
    expect_contains "$(cat rendered.yaml)" "type: NodePort"
    expect_contains "$(cat rendered.yaml)" "nodePort: 30080"
}

c04_docs_route() {
    text_of docs_route > route.yaml
    url=https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
    trap 'kubectl delete -f "$url" --ignore-not-found > /dev/null 2>&1' EXIT
    kubectl apply --server-side -f "$url" > /dev/null || fail "could not install the Gateway API types"
    kubectl wait --for=condition=Established crd/httproutes.gateway.networking.k8s.io --timeout=60s > /dev/null
    kubectl apply -f route.yaml > /dev/null || fail "kubectl apply failed"
    expect "$(kubectl get httproute docs -o jsonpath='{.spec.parentRefs[0].name}')" "traefik-gateway"
    expect "$(kubectl get httproute docs -o jsonpath='{.spec.hostnames[0]}')" "docs.example"
    expect "$(kubectl get httproute docs -o jsonpath='{.spec.rules[0].matches[0].path.type} {.spec.rules[0].matches[0].path.value}')" "PathPrefix /guide"
    expect "$(kubectl get httproute docs -o jsonpath='{.spec.rules[0].backendRefs[0].name} {.spec.rules[0].backendRefs[0].port}')" "docs 80"
}

c05_site_certificate() {
    text_of site_certificate > certificate.yaml
    trap 'kubectl delete certificate site --ignore-not-found > /dev/null 2>&1
          kubectl delete clusterissuer learn-quiz-selfsigned --ignore-not-found > /dev/null 2>&1
          helm uninstall cert-manager -n learn-quiz-cert-manager --wait > /dev/null 2>&1
          kubectl delete namespace learn-quiz-cert-manager --ignore-not-found > /dev/null 2>&1' EXIT
    helm install cert-manager oci://quay.io/jetstack/charts/cert-manager --version v1.22.0 \
        -n learn-quiz-cert-manager --create-namespace --set crds.enabled=true --set crds.keep=false --wait > /dev/null 2>&1 ||
        fail "could not install cert-manager"
    printf 'apiVersion: cert-manager.io/v1\nkind: ClusterIssuer\nmetadata:\n  name: learn-quiz-selfsigned\nspec:\n  selfSigned: {}\n' |
        kubectl apply -f - > /dev/null || fail "could not make the issuer"
    kubectl apply -f certificate.yaml > /dev/null || fail "kubectl apply failed"
    kubectl wait --for=condition=Ready certificate/site --timeout=60s > /dev/null || fail "the certificate site did not become ready"
    expect "$(kubectl get certificate site -o jsonpath='{.spec.secretName}')" "site-tls"
    expect "$(kubectl get certificate site -o jsonpath='{.spec.dnsNames}')" '["site.example","www.site.example"]'
    expect "$(kubectl get secret site-tls -o jsonpath='{.type}')" "kubernetes.io/tls"
}

c06_web_autoscaler() {
    apply_text web_autoscaler
    expect "$(kubectl get hpa web -o jsonpath='{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}')" "Deployment/web"
    expect "$(kubectl get hpa web -o jsonpath='{.spec.minReplicas} {.spec.maxReplicas}')" "2 5"
    expect "$(kubectl get hpa web -o jsonpath='{.spec.metrics[0].resource.name} {.spec.metrics[0].resource.target.averageUtilization}')" "cpu 70"
}

c07_hello_page() {
    kubectl create deployment hello --image=nginx:1.30-alpine > /dev/null
    kubectl expose deployment hello --port=80 > /dev/null
    kubectl rollout status deployment/hello --timeout=60s > /dev/null || fail "hello did not start"
    expect_contains "$(hello_page)" "<title>Welcome to nginx!</title>"
}

c08_grafana_password() {
    kubectl create secret generic grafana --from-literal=admin-user=admin --from-literal=admin-password=s3cret-Quiz > /dev/null
    expect "$(grafana_password)" "s3cret-Quiz"
}
