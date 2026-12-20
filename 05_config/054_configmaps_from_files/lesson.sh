# 054: ConfigMaps made from files
#
# Settings often live in files already. `kubectl create configmap` can read
# them:
#
#   --from-file=FILE        one key, named after the file, holding all of it
#   --from-file=KEY=FILE    the same, under a key you choose
#   --from-file=FOLDER      one key for each file in the folder
#   --from-env-file=FILE    one key for each NAME=value line
#
# With --dry-run=client -o yaml it only prints the ConfigMap, which is a
# handy way to write a YAML file from files you already have.
#
# Run: ./run 54

kubectl create configmap app --from-file=app.properties --from-file=nginx=conf/nginx-extra.conf
kubectl get configmap app -o yaml

kubectl create configmap conf --from-file=conf --dry-run=client -o yaml
kubectl create configmap env --from-env-file=settings.env --dry-run=client -o yaml

kubectl delete configmap app

# TRY IT: `kubectl create secret generic` takes the same --from-file and
# --from-env-file options. Make a Secret from settings.env.
