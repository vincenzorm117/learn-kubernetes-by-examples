# 088: A first Helm chart
#
# Helm is a package manager for Kubernetes. A package is called a chart: a
# folder with Chart.yaml, which names and versions it, values.yaml, which
# holds its settings, and a templates folder of manifests with blanks in
# them. Helm fills the blanks, written {{ ... }}, from the settings and from
# the release: one installation of the chart, with a name of its own.
#
# `helm lint` checks a chart for mistakes; lines marked [INFO] are only
# suggestions. `helm template` fills in the
# templates and prints the result, without touching the cluster. Here the
# same chart gives two releases, demo and other, with different names.
#
# Run: ./run 88

helm lint hello
helm template demo hello
helm template other hello

# TRY IT: run `helm create mychart` in a folder of your own, and read the
# much fuller chart that Helm starts you with.
