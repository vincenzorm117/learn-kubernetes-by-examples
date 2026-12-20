# 091: Upgrading and rolling back a release
#
# `helm upgrade` renders the chart again, with new settings or a new version
# of the chart, and changes the release to match. Each install, upgrade and
# rollback adds a revision, and `helm history` lists them. `helm rollback`
# goes back to the settings of an earlier revision, by adding a new revision
# with those settings.
#
# `helm upgrade --install` installs the release if it is not there yet, and
# upgrades it if it is, which suits scripts that run again and again.
#
# Run: ./run 91

helm upgrade --install demo hello --wait --timeout 60s
kubectl get deployment demo-hello
helm upgrade demo hello --set replicas=3 --wait --timeout 60s
kubectl get deployment demo-hello
helm history demo
helm rollback demo 1 --wait --timeout 60s
kubectl get deployment demo-hello
helm history demo
helm uninstall demo

# TRY IT: upgrade with --set image=nginx:no-such-tag --wait --timeout 20s.
# What does history show for that revision, and how do you get back?
