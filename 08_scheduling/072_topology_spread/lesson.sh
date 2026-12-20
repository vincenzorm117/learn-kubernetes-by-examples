# 072: Spreading pods evenly
#
# A topology spread constraint spreads a group of pods over the values of a
# node label, such as hostnames or zones. maxSkew is how uneven it may get:
# with 1, no place may have more than one pod more than any other.
#
# The control-plane node has a taint these pods do not tolerate. By default
# the spread still counts it, as a place with no pods, which would allow
# only one pod on each worker. nodeTaintsPolicy: Honor leaves it out, so the
# four pods are spread two and two over the workers.
#
# Run: ./run 72

kubectl apply -f deployment.yaml
kubectl rollout status deployment/even --timeout=60s
kubectl get pods -l app=even -o custom-columns=NODE:.spec.nodeName --no-headers | sort | uniq -c

kubectl delete -f deployment.yaml

# TRY IT: remove nodeTaintsPolicy and apply it again. How many pods run, and
# what does the Pending one's PodScheduled condition say?
