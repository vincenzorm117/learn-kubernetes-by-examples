# 116: A Service that reaches nothing
#
# A Service sends traffic only to the ready pods its selector matches, its
# endpoints (lesson 040). When a Service does not answer, look at them
# first. No endpoints means that the selector matches no pod, or that none
# of the pods it matches is ready. Here the selector has a typo, so the
# EndpointSlice lists no address, and a request is refused at once.
#
# Comparing the Service's selector with the pods' labels shows the typo.
# Changing the selector fixes it, and the endpoints appear by themselves.
#
# Run: ./run 116

kubectl apply -f deployment.yaml -f service.yaml
kubectl run client --image=busybox:1.38 -- sleep 3600
kubectl rollout status deployment/web --timeout=60s
kubectl wait --for=condition=Ready pod/client --timeout=60s

kubectl exec client -- wget -q -T 3 -O - http://web
kubectl get endpointslices -l kubernetes.io/service-name=web
kubectl get service web -o jsonpath='{.spec.selector}{"\n"}'
kubectl get pods -l app=web --show-labels

kubectl patch service web -p '{"spec":{"selector":{"app":"web"}}}'
kubectl get endpointslices -l kubernetes.io/service-name=web
kubectl exec client -- wget -q -T 3 -O - http://web | head -n 4

kubectl delete pod client --now
kubectl delete -f deployment.yaml -f service.yaml

# TRY IT: put the selector right, but set targetPort to 8080, where nginx
# does not listen. What do the endpoints show now, and what does wget say?
