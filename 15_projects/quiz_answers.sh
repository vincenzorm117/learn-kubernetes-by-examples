# Worked answers for quiz 15: Putting it together
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Redis for an app to use: a Deployment named cache, with one replica of
# redis:8.12-alpine and the label app: cache on its pods, and a readiness
# probe that runs `redis-cli ping`; and a Service named cache, on port 6379.
# (Lessons 117 and 120)
cache_manifest() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
        - name: redis
          image: redis:8.12-alpine
          ports:
            - containerPort: 6379
          readinessProbe:
            exec:
              command: ["redis-cli", "ping"]
---
apiVersion: v1
kind: Service
metadata:
  name: cache
spec:
  selector:
    app: cache
  ports:
    - port: 6379
EOF
}

# 2. A small website: a ConfigMap named page whose key index.html holds the
# text Hello from the quiz; a Deployment named web with two replicas of
# nginx:1.30-alpine that serves that file, by mounting the ConfigMap at
# /usr/share/nginx/html, and has a readiness probe that fetches / on port
# 80; and a Service named web on port 80. (Lesson 117)
website_manifest() {
    cat <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: page
data:
  index.html: Hello from the quiz
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:1.30-alpine
          volumeMounts:
            - name: page
              mountPath: /usr/share/nginx/html
          readinessProbe:
            httpGet:
              path: /
              port: 80
      volumes:
        - name: page
          configMap:
            name: page
---
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
EOF
}

# 3. The check puts a Kustomize base in the folder base/: a Deployment named
# web with one replica, and a Service named web. Write the kustomization.yaml
# of an overlay in the folder prod/, next to base/, that uses the base, runs
# three replicas of web, puts prod- in front of every name, and adds the
# label env: prod to everything. (Lesson 118)
prod_kustomization() {
    # The replicas entry names the Deployment as it is in the base, before
    # the prefix. includeSelectors: false leaves the selectors as they were.
    cat <<'EOF'
resources:
  - ../base

namePrefix: prod-

labels:
  - pairs:
      env: prod
    includeSelectors: false

replicas:
  - name: web
    count: 3
EOF
}

# 4. The check makes a Helm chart in the folder chart/, with this
# values.yaml:
#
#     replicas: 1
#     image: nginx:1.30-alpine
#
# Write its template, templates/deployment.yaml: a Deployment named after
# the release, with as many replicas as the value replicas, running the
# image in the value image. Its pods need a label that its selector matches.
# (Lesson 119)
deployment_template() {
    cat <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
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
        - name: app
          image: {{ .Values.image }}
EOF
}
