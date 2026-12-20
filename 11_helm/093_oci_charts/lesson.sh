# 093: Charts in an image registry (OCI)
#
# Charts can also be stored in the same kind of registry as container
# images, in the OCI format. Such a chart needs no `helm repo add`: you name
# it with oci://, the registry and the path, as with Traefik's chart below.
#
# To publish your own, `helm package` packs the chart folder into a .tgz
# file, and `helm push` uploads it. Here the registry is a registry:3
# container on your own machine, on port 5002. It speaks plain HTTP, not
# HTTPS, which Helm accepts only with --plain-http. The curl waits until the
# registry answers.
#
# Run: ./run 93

helm show chart oci://ghcr.io/traefik/helm/traefik --version 43.3.0

docker run -d --name k8s-learn-registry -p 5002:5000 registry:3
curl -s -o /dev/null --retry 10 --retry-connrefused --retry-delay 1 http://localhost:5002/v2/

helm package hello --destination learn-packages
helm push learn-packages/hello-0.1.0.tgz oci://localhost:5002/charts --plain-http
helm show chart oci://localhost:5002/charts/hello --version 0.1.0 --plain-http
helm install demo oci://localhost:5002/charts/hello --version 0.1.0 --plain-http --wait --timeout 60s
helm list
helm uninstall demo

docker rm -f k8s-learn-registry
rm -rf learn-packages

# TRY IT: change the version in hello/Chart.yaml to 0.2.0, package and push
# it too, and install the release with --version 0.2.0.
