# Worked answers for quiz 4: Services
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Write a ClusterIP service called web that sends port 80 to port 80 of
# the pods labelled app=web. (Lesson 038)
web_service_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
EOF
}

# 2. Make the same service, called web, with one kubectl expose command
# instead of a manifest. (Lesson 038)
expose_web() {
    kubectl expose deployment web --port=80
}

# 3. Print only the cluster IP of the service web. (Lesson 038)
web_ip() {
    kubectl get service web -o jsonpath='{.spec.clusterIP}'
}

# 4. The service web also exists in the namespace learn-quiz-other. From the
# pod client, fetch its page with wget, and print it. (Lesson 039)
fetch_from_other_namespace() {
    # The short name would find web in the pod's own namespace; adding the
    # namespace reaches the other one.
    kubectl exec client -- wget -q -O - http://web.learn-quiz-other
}

# 5. Print the IP addresses that the EndpointSlices of the service web hold,
# one per line. (Lesson 040)
endpoint_ips() {
    kubectl get endpointslices -l kubernetes.io/service-name=web \
        -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}'
}

# 6. Write a NodePort service called web-np that sends port 80 to port 80 of
# the pods labelled app=web, on node port 30080. (Lesson 041)
nodeport_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web-np
spec:
  type: NodePort
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
      nodePort: 30080
EOF
}

# 7. Write a LoadBalancer service called web-lb for port 80 of the pods
# labelled app=web. (Lesson 042)
loadbalancer_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web-lb
spec:
  type: LoadBalancer
  selector:
    app: web
  ports:
    - port: 80
EOF
}

# 8. Write a headless service called web-headless for port 80 of the pods
# labelled app=web. (Lesson 043)
headless_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web-headless
spec:
  clusterIP: None
  selector:
    app: web
  ports:
    - port: 80
EOF
}

# 9. Write a service called db that is only an alias for the name
# web.quiz.svc.cluster.local. (Lesson 044)
alias_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: db
spec:
  type: ExternalName
  externalName: web.quiz.svc.cluster.local
EOF
}

# 10. Forward port 8081 of this machine to the service web, print the page
# that http://localhost:8081 gives, and stop the forwarding. (Lesson 045)
forward_and_fetch() {
    # Its messages go to /dev/null, so that only the page is printed.
    kubectl port-forward service/web 8081:80 > /dev/null &
    forward=$!
    curl -s --retry 10 --retry-connrefused --retry-delay 1 http://localhost:8081
    kill -INT $forward
}

# 11. Write a network policy called web-from-frontend that lets only pods
# labelled role=frontend connect to the pods labelled app=web. (Lesson 046)
policy_manifest() {
    cat <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: web-from-frontend
spec:
  podSelector:
    matchLabels:
      app: web
  ingress:
    - from:
        - podSelector:
            matchLabels:
              role: frontend
EOF
}
