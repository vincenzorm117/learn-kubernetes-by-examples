# 035: CronJobs: Jobs on a schedule
#
# A CronJob makes a Job at the times in its schedule, written like a line
# of the Unix cron table: minute, hour, day of month, month, day of week.
# "0 6 * * *" means at minute 0 of hour 6, every day; "*/5 * * * *" would be
# every five minutes.
#
# To try a CronJob without waiting for its time, `kubectl create job
# --from=cronjob/...` makes a Job from its template at once.
#
# Run: ./run 35

kubectl apply -f cronjob.yaml
kubectl get cronjob report
kubectl create job report-now --from=cronjob/report
kubectl wait --for=condition=Complete job/report-now --timeout=60s
kubectl logs job/report-now
kubectl delete job report-now
kubectl delete -f cronjob.yaml

# TRY IT: change the schedule to "* * * * *" (every minute), apply it, and
# run `kubectl get jobs` over a few minutes. Look up successfulJobsHistoryLimit
# with kubectl explain to see why the list stops growing.
