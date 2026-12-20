# Worked answers for quiz 13: Popular add-ons with Helm
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Write an Ingress named shop, for the ingress class traefik, that sends
# every request for the host shop.example to port 80 of the Service shop.
# (Lesson 103)
shop_ingress() {
    cat <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
spec:
  ingressClassName: traefik
  rules:
    - host: shop.example
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: shop
                port:
                  number: 80
EOF
}

# 2. Write an Ingress named app, for the ingress class traefik, for the host
# app.example: requests under /api go to port 8080 of the Service api, and
# all others to port 80 of the Service web. (Lesson 104)
app_ingress() {
    cat <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: app
spec:
  ingressClassName: traefik
  rules:
    - host: app.example
      http:
        paths:
          # The longer path wins, whatever the order.
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api
                port:
                  number: 8080
          - path: /
            pathType: Prefix
            backend:
              service:
                name: web
                port:
                  number: 80
EOF
}

# 3. Write a values file for the Traefik chart (43.3.0) that makes its
# Service a NodePort, with the web entrypoint on node port 30080.
# (Lesson 103)
traefik_values() {
    cat <<'EOF'
service:
  spec:
    type: NodePort
ports:
  web:
    nodePort: 30080
EOF
}

# 4. Write an HTTPRoute named docs that attaches to the Gateway
# traefik-gateway, and sends requests for the host docs.example whose path
# starts with /guide to port 80 of the Service docs. (Lesson 105)
docs_route() {
    cat <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: docs
spec:
  parentRefs:
    - name: traefik-gateway
  hostnames:
    - docs.example
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /guide
      backendRefs:
        - name: docs
          port: 80
EOF
}

# 5. Write a cert-manager Certificate named site, for the names site.example
# and www.site.example, stored in the Secret site-tls, and signed by the
# ClusterIssuer learn-quiz-selfsigned. (Lesson 106)
site_certificate() {
    cat <<'EOF'
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: site
spec:
  secretName: site-tls
  dnsNames:
    - site.example
    - www.site.example
  issuerRef:
    kind: ClusterIssuer
    name: learn-quiz-selfsigned
EOF
}

# 6. Write a HorizontalPodAutoscaler named web for the Deployment web, which
# keeps between 2 and 5 pods, aiming at 70% average CPU use. (Lesson 108)
web_autoscaler() {
    cat <<'EOF'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 5
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
EOF
}

# 7. A Service named hello, on port 80, serves a page at /. Print that page,
# fetched through the API server's proxy. The Service is in the namespace
# quiz. (Lesson 109)
hello_page() {
    kubectl get --raw /api/v1/namespaces/quiz/services/hello:80/proxy/
}

# 8. The Secret grafana holds Grafana's password under the key
# admin-password. Print the password as plain text. (Lesson 110)
grafana_password() {
    kubectl get secret grafana -o jsonpath='{.data.admin-password}' | base64 -d
}
