# 092: Charts from a repository
#
# Most charts are published in a chart repository: a web site with an index
# of charts and their versions. `helm repo add` gives one a short name,
# `helm search repo` searches the ones you have added, `helm show` prints a
# chart's details, and `helm pull` downloads it, here unpacked with --untar,
# so you can read it before you install it.
#
# Helm normally keeps its list of repositories in a folder of its own. So
# that this lesson leaves your Helm settings alone, the two HELM_ variables
# point Helm at a list and a cache in this folder instead, which the lesson
# removes at the end. Lesson 107 installs this chart.
#
# Run: ./run 92

export HELM_REPOSITORY_CONFIG="$PWD/learn-repositories.yaml"
export HELM_REPOSITORY_CACHE="$PWD/learn-repository-cache"

helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm repo list
helm search repo metrics-server
helm search repo metrics-server/metrics-server --versions | head -n 4
helm show chart metrics-server/metrics-server --version 3.14.0
helm show values metrics-server/metrics-server --version 3.14.0 | head -n 15
helm pull metrics-server/metrics-server --version 3.14.0 --untar --untardir learn-charts
ls learn-charts/metrics-server

rm -rf learn-repositories.yaml learn-repositories.lock learn-repository-cache learn-charts

# TRY IT: add the repository https://grafana-community.github.io/helm-charts
# as grafana-community, and search it for grafana.
