# 033: Jobs: run something to the end
#
# A Deployment keeps a program running. A Job runs one until it succeeds,
# such as a backup or a data import, and then stops. If its pod fails, the
# Job makes a new one (lesson 034). When it has succeeded, the Job is
# Complete, and keeps its finished pod so you can read the logs.
#
# `kubectl logs job/count` finds the Job's pod for you.
#
# Run: ./run 33

kubectl apply -f job.yaml
kubectl wait --for=condition=Complete job/count --timeout=60s
kubectl get job count
kubectl get pods -l job-name=count
kubectl logs job/count
kubectl delete -f job.yaml

# TRY IT: add ttlSecondsAfterFinished: 10 to the Job's spec, and see what
# happens to it a little while after it completes.
