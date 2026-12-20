# Worked answers for quiz 14: Troubleshooting
#
# There is often more than one good answer. If the checks pass, yours is fine.

# 1. Print only the events that report a problem, for everything in the
# namespace. (Lesson 111)
warnings_only() {
    kubectl events --types=Warning
}

# 2. The pod crashy keeps failing. Print only the exit code its container
# had the last time it ended. (Lesson 112)
last_exit_code() {
    kubectl get pod crashy -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}'
}

# 3. Print what the container of the pod crashy printed before it last
# failed. (Lesson 112)
previous_output() {
    kubectl logs crashy --previous
}

# 4. The pod typo cannot pull its image. Make it run nginx:1.30-alpine
# instead, without deleting it. (Lesson 113)
fix_typo() {
    # kubectl run named the container after the pod.
    kubectl set image pod/typo typo=nginx:1.30-alpine
}

# 5. The pod picky is Pending. Print only the message of its PodScheduled
# condition, which says why. (Lesson 114)
why_pending() {
    kubectl get pod picky -o jsonpath='{.status.conditions[?(@.type=="PodScheduled")].message}'
}

# 6. The pod web runs nginx in a container named web, and has no tools of
# its own that you may use. Print the output of `ps`, run in a busybox:1.38
# debug container that sees the processes of the container web. (Lesson 115)
debug_ps() {
    kubectl debug web --image=busybox:1.38 --target=web --container=debugger -- ps > /dev/null 2>&1
    kubectl wait --for=jsonpath='{.status.ephemeralContainerStatuses[0].state.terminated.reason}'=Completed pod/web --timeout=60s > /dev/null
    kubectl logs web -c debugger
}

# 7. The Deployment shop runs pods labelled app: shop and tier: front, which
# listen on port 80. Write a Service named shop, on port 80, that reaches
# them. (Lesson 116)
shop_service_manifest() {
    # Selecting on app: shop alone would work too.
    cat <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: shop
spec:
  selector:
    app: shop
    tier: front
  ports:
    - port: 80
      targetPort: 80
EOF
}

# 8. The Service web has a mistake in its selector, so it reaches no pod.
# The pods it should reach are labelled app: web. Fix the Service.
# (Lesson 116)
fix_selector() {
    kubectl patch service web -p '{"spec":{"selector":{"app":"web"}}}'
}

# 9. Print the IP addresses of the endpoints of the Service web, one per
# line, and nothing else. (Lesson 116)
endpoint_addresses() {
    kubectl get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}'
}
