# 085: Generating ConfigMaps and Secrets
#
# A generator makes a ConfigMap or a Secret (section 5) from values and
# files, so you do not write them out by hand. Kustomize adds a hash of the
# contents to the name, such as settings-7b2k5c8d9f, and changes every place
# that refers to it, such as the deployment's envFrom, to match.
#
# Change a value, and the name changes too. The deployment then refers to a
# new ConfigMap, which makes its pods restart with the new values. With a
# fixed name, running pods would keep the old values.
#
# kube-root-ca.crt is a ConfigMap that Kubernetes puts in every namespace.
#
# Run: ./run 85

kubectl kustomize .
kubectl apply -k .
kubectl rollout status deployment/web --timeout=60s
kubectl get configmaps,secrets
kubectl exec deploy/web -- printenv GREETING COLOR MOTD
kubectl delete -k .

# TRY IT: change GREETING to hi, apply again, and run `kubectl get
# configmaps`. What happened to the old ConfigMap?
