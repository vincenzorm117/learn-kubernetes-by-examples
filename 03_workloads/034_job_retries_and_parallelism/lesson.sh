# 034: Jobs that run in parallel, and Jobs that fail
#
# completions says how many pods must succeed before the Job is done, and
# parallelism how many may run at the same time. That is a simple way to
# split work over several pods.
#
# When a pod fails, the Job makes a new one, waiting longer each time (10
# seconds, then 20, ...). backoffLimit is how many retries it allows, 6 by
# default; after that the Job gets the condition Failed, and stops.
#
# Run: ./run 34

kubectl apply -f parallel.yaml -f failing.yaml
kubectl wait --for=condition=Complete job/parallel --timeout=90s
kubectl get pods -l job-name=parallel
kubectl wait --for=condition=Failed job/failing --timeout=90s
kubectl get pods -l job-name=failing
kubectl get job failing -o jsonpath='{.status.conditions[?(@.type=="Failed")].reason}{"\n"}'
kubectl delete -f parallel.yaml -f failing.yaml

# TRY IT: give parallel completions: 6 and parallelism: 3. How long does it
# take now?
