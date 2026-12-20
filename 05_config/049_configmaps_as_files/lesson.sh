# 049: ConfigMap values as files
#
# A ConfigMap can also become a volume: a folder with one file per key, the
# key as the file's name and the value as its contents. Mounted in a
# container, it replaces whatever the image had in that folder. Here it
# gives nginx its web pages, so changing the site needs no new image.
#
# Run: ./run 49

kubectl apply -f configmap.yaml -f pod.yaml
kubectl wait --for=condition=Ready pod/web --timeout=60s
kubectl exec web -- ls /usr/share/nginx/html
kubectl exec web -- wget -q -O - http://localhost/
kubectl exec web -- wget -q -O - http://localhost/about.html

kubectl delete -f pod.yaml -f configmap.yaml

# TRY IT: under configMap in pod.yaml, add `items` to mount only index.html:
#   items:
#     - key: index.html
#       path: index.html
