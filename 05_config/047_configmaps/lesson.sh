# 047: ConfigMaps: settings kept apart from the image
#
# A ConfigMap holds settings as keys and text values, separately from any
# image, so the same image can run with different settings in different
# places. Pods read them as environment variables or as files (the next two
# lessons).
#
# `kubectl create configmap` makes one from the command line, and a YAML file
# can describe one too, as configmap.yaml does. A value can be long, even a
# whole file.
#
# Run: ./run 47

kubectl create configmap greetings --from-literal=morning=hello --from-literal=evening=goodnight
kubectl get configmap greetings -o yaml

kubectl apply -f configmap.yaml
kubectl get configmaps
kubectl describe configmap app-settings
kubectl get configmap app-settings -o jsonpath='{.data.colour}{"\n"}'

kubectl delete configmap greetings
kubectl delete -f configmap.yaml

# TRY IT: change colour in configmap.yaml to green, apply it again, and print
# it with jsonpath.
