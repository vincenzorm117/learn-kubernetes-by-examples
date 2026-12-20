# 017: Choosing the command: command and args
#
# A container runs its image's own command unless the manifest says
# otherwise. command replaces the image's ENTRYPOINT, and args replaces its
# CMD, which are the program and its arguments (the Docker course explains
# both). Each is a list, one item per word.
#
# restartPolicy: Never lets each pod finish once its command ends (lesson
# 022), and the waits wait for it to succeed.
#
# Run: ./run 17

kubectl apply -f pods.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/greeter pod/shell --timeout=60s
kubectl logs greeter
kubectl logs shell
kubectl delete -f pods.yaml

# TRY IT: keep only args: ["hello"] in greeter, with no command. Why does
# that fail? (busybox's image has no ENTRYPOINT, so "hello" becomes the
# program to run.)
