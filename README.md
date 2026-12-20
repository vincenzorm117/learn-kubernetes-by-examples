# Learn Kubernetes by examples

120 small Kubernetes examples, in order. Each one teaches a single new thing, and builds only on the ones before it. After each section, a quiz of small challenges lets you test yourself. They are written for people who can already program and know a little Docker, but are new to Kubernetes. Two sections show how to run popular software on Kubernetes: PostgreSQL, Redis, MariaDB, MongoDB, RabbitMQ and Memcached, and the add-ons most clusters have, installed with Helm: Traefik, the Gateway API, cert-manager, metrics-server, Prometheus and Grafana.

If you are new to containers, [Learn Docker by examples](https://github.com/vincenzorm117/learn-docker-by-examples) comes first.

## Setting up

You need four tools:

- [Docker](https://docs.docker.com/get-started/get-docker/), running. The course's cluster runs inside it, so give Docker at least 4 GB of memory.
- [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation), which makes a Kubernetes cluster out of Docker containers.
- [kubectl](https://kubernetes.io/docs/tasks/tools/), the command that talks to a cluster.
- [Helm](https://helm.sh/docs/intro/install/), the package manager for Kubernetes, used from section 11 on.

On macOS with Homebrew: `brew install kind kubectl helm`.

Then create the course's cluster, which has one control-plane node and two worker nodes, and run a lesson by its number:

```sh
./cluster up
./run 1
```

The script prints each command of the lesson after a `$`, followed by what it printed. A command that runs inside `$(...)` is shown with `$$`.

`./run` and `./quiz` only work while kubectl is pointed at the course's cluster, `kind-k8s-learn`, so a lesson can never change another cluster you use. `./cluster up` points kubectl at it; to switch back later, use `kubectl config use-context` with the name of your other cluster. When you are done with the course, `./cluster down` deletes the cluster and everything in it.

The scripts need a POSIX shell, as on macOS, Linux or WSL on Windows. Without the script, open the lesson and type its commands yourself, from the folder the lesson is in.

### The images the lessons use

The lessons use a small set of images. The nodes of the cluster download each one from Docker Hub the first time a lesson needs it:

```text
nginx:1.30-alpine   busybox:1.38          alpine:3.25        python:3.14-alpine
postgres:18-alpine  redis:8.12-alpine     mariadb:11.8       mongo:8.0
memcached:1.6-alpine  rabbitmq:4.4-management-alpine
traefik:v3.8.2      grafana/grafana:13.4.0-distroless
```

The Helm lessons also use images from quay.io and registry.k8s.io, which their charts name.

Docker Hub limits how many images you can download in an hour without an account. If a pod stays in `ErrImagePull` or `ImagePullBackOff` and its events mention too many requests, wait a while, or download the image on your own machine (after `docker login`, which raises the limit) and copy it into the cluster: `docker pull redis:8.12-alpine` then `kind load docker-image --name k8s-learn redis:8.12-alpine`.

## Layout

Each section has its own folder, holding its lessons in order, followed by its quiz and the worked answers. A lesson that needs files of its own, such as YAML manifests, is a folder with a `lesson.sh` inside:

```text
01_basics/
    001_cluster_info.sh
    ...
    011_generating_yaml.sh
    quiz.sh            # ./quiz 1
    quiz_answers.sh
02_pods/
    012_pod_manifest/
        lesson.sh      # ./run 12
        pod.yaml
...
```

## How to use a lesson

1. Open the lesson and read the comment at the top, then the commands, and any files next to them.
2. Guess what it prints, then run it.
3. Uncomment the lines marked `ERROR`, one at a time, run the lesson again, and read what kubectl says. Each shows a mistake that Kubernetes catches, with part of the message you get.
4. Do the `TRY IT` exercise at the bottom.

Some commands in the lessons fail on purpose, to show what failure looks like. The lesson's comments say so.

## Cleaning up

Each lesson removes everything it made when it finishes, so the cluster ends as it started. If you stop a lesson halfway with Ctrl-C, or experiment on your own, remove what is left with:

```sh
./cleanup
```

It works only on the course's cluster: it removes Helm releases, the namespaces the lessons make, everything in the `default` namespace apart from what Kubernetes itself keeps there, and the cluster-wide things the lessons name `learn-...`. To start completely fresh instead, run `./cluster down` and then `./cluster up`.

## Quizzes

Each section ends with a quiz, 148 challenges in all. Each challenge asks for some kubectl (or Helm) commands, or for a file such as a manifest.

```sh
./quiz 5      # check quiz 5
./quiz 5 3    # check only challenge 3, with full details
```

1. Open the quiz file in the section folder, such as `05_config/quiz.sh`.
2. Replace each `todo` (or `TODO`, for a file) with your own answer. Every challenge names the lesson to go back to if you are stuck.
3. Run the quiz as often as you like. It lists each challenge as `ok`, `todo` or `FAILED`, and shows your score.

The checks run in a namespace of their own, `quiz`, which is made fresh for each check and removed afterwards. They use a private copy of your kubectl settings, so your own settings are never changed.

Worked answers are next to each quiz, in `quiz_answers.sh`. To start a quiz again, run `git restore 05_config/quiz.sh`.

## Lessons

- [Getting started](#getting-started) (001-011)
- [Pods and manifests](#pods-and-manifests) (012-025)
- [Deployments and other workloads](#deployments-and-other-workloads) (026-037)
- [Services](#services) (038-046)
- [ConfigMaps and Secrets](#configmaps-and-secrets) (047-054)
- [Storage](#storage) (055-061)
- [Probes and shutdown](#probes-and-shutdown) (062-067)
- [Scheduling](#scheduling) (068-073)
- [Namespaces and access control](#namespaces-and-access-control) (074-081)
- [Declarative files, Kustomize and your own images](#declarative-files-kustomize-and-your-own-images) (082-087)
- [Helm](#helm) (088-093)
- [Databases, caches and queues](#databases-caches-and-queues) (094-102)
- [Popular add-ons with Helm](#popular-add-ons-with-helm) (103-110)
- [Troubleshooting](#troubleshooting) (111-116)
- [Putting it together](#putting-it-together) (117-120)

### Getting started

- [001](01_basics/001_cluster_info.sh) Talking to the cluster
- [002](01_basics/002_nodes.sh) Nodes
- [003](01_basics/003_first_pod.sh) Your first pod
- [004](01_basics/004_waiting_for_pods.sh) Waiting until a pod is ready
- [005](01_basics/005_describe_and_events.sh) What happened to a pod: describe and events
- [006](01_basics/006_logs.sh) Reading a pod's output with kubectl logs
- [007](01_basics/007_exec.sh) Running a command inside a pod
- [008](01_basics/008_one_off_pods.sh) One-off pods
- [009](01_basics/009_output_formats.sh) Choosing what kubectl prints
- [010](01_basics/010_explain_and_api_resources.sh) What can go in the cluster: api-resources and explain
- [011](01_basics/011_generating_yaml.sh) Letting kubectl write the YAML

**Quiz 1:** [13 challenges](01_basics/quiz.sh) ([answers](01_basics/quiz_answers.sh))

### Pods and manifests

- [012](02_pods/012_pod_manifest/) Describing a pod in a file
- [013](02_pods/013_changing_a_pod/) Changing a pod by applying again
- [014](02_pods/014_labels/) Labels
- [015](02_pods/015_selectors/) Picking things by label: selectors
- [016](02_pods/016_annotations/) Annotations
- [017](02_pods/017_command_and_args/) Choosing the command: command and args
- [018](02_pods/018_environment_variables/) Environment variables
- [019](02_pods/019_multi_container_pods/) Several containers in one pod
- [020](02_pods/020_init_containers/) Init containers: steps before the main container
- [021](02_pods/021_sidecar_containers/) Sidecar containers
- [022](02_pods/022_restart_policy/) When containers are started again: restartPolicy
- [023](02_pods/023_requests_and_limits/) CPU and memory: requests and limits
- [024](02_pods/024_pod_phases_and_conditions/) A pod's phase and conditions
- [025](02_pods/025_port_forward/) Reaching a pod from your machine: port-forward

**Quiz 2:** [14 challenges](02_pods/quiz.sh) ([answers](02_pods/quiz_answers.sh))

### Deployments and other workloads

- [026](03_workloads/026_replicasets/) ReplicaSets: keeping a number of pods running
- [027](03_workloads/027_deployments/) Deployments
- [028](03_workloads/028_scaling/) Scaling a Deployment
- [029](03_workloads/029_rolling_updates/) Rolling updates
- [030](03_workloads/030_rollout_history_and_undo/) Rollout history and undo
- [031](03_workloads/031_deployment_strategies/) How a Deployment replaces pods: strategies
- [032](03_workloads/032_daemonsets/) DaemonSets: one pod on every node
- [033](03_workloads/033_jobs/) Jobs: run something to the end
- [034](03_workloads/034_job_retries_and_parallelism/) Jobs that run in parallel, and Jobs that fail
- [035](03_workloads/035_cronjobs/) CronJobs: Jobs on a schedule
- [036](03_workloads/036_statefulsets/) StatefulSets: pods with a fixed identity
- [037](03_workloads/037_owners_and_garbage_collection/) Owners and garbage collection

**Quiz 3:** [14 challenges](03_workloads/quiz.sh) ([answers](03_workloads/quiz_answers.sh))

### Services

- [038](04_services/038_clusterip_services/) Services: one address for many pods
- [039](04_services/039_service_dns/) Finding services by name
- [040](04_services/040_endpointslices/) Which pods a service sends to: EndpointSlices
- [041](04_services/041_nodeport_services/) Reaching a service from outside: NodePort
- [042](04_services/042_loadbalancer_services/) LoadBalancer services, and why this one stays pending
- [043](04_services/043_headless_services/) Headless services
- [044](04_services/044_externalname_services/) ExternalName services: an alias
- [045](04_services/045_port_forward_to_a_service/) Reaching a service from your machine with port-forward
- [046](04_services/046_network_policies/) Network policies: who may connect to whom

**Quiz 4:** [11 challenges](04_services/quiz.sh) ([answers](04_services/quiz_answers.sh))

### ConfigMaps and Secrets

- [047](05_config/047_configmaps/) ConfigMaps: settings kept apart from the image
- [048](05_config/048_configmaps_as_environment/) ConfigMap values as environment variables
- [049](05_config/049_configmaps_as_files/) ConfigMap values as files
- [050](05_config/050_updating_configmaps/) Changing a ConfigMap while pods use it
- [051](05_config/051_secrets/) Secrets
- [052](05_config/052_secrets_as_files/) Using Secrets in pods
- [053](05_config/053_downward_api/) Telling a pod about itself: the downward API
- [054](05_config/054_configmaps_from_files/) ConfigMaps made from files

**Quiz 5:** [11 challenges](05_config/quiz.sh) ([answers](05_config/quiz_answers.sh))

### Storage

- [055](06_storage/055_emptydir/) emptyDir: a folder shared by a pod's containers
- [056](06_storage/056_hostpath/) hostPath: a folder on the node
- [057](06_storage/057_persistent_volume_claims/) Storage that outlives pods: PersistentVolumeClaims
- [058](06_storage/058_storage_classes/) Storage classes
- [059](06_storage/059_static_persistent_volumes/) Volumes made by hand
- [060](06_storage/060_statefulset_volume_claims/) A volume for each pod of a StatefulSet
- [061](06_storage/061_reclaim_policy/) What happens to the data: reclaim policies

**Quiz 6:** [8 challenges](06_storage/quiz.sh) ([answers](06_storage/quiz_answers.sh))

### Probes and shutdown

- [062](07_health/062_liveness_probes/) Liveness probes: restarting a stuck container
- [063](07_health/063_readiness_probes/) Readiness probes: only send traffic to pods that are ready
- [064](07_health/064_startup_probes/) Startup probes: giving a slow program time to start
- [065](07_health/065_graceful_shutdown/) Stopping gracefully
- [066](07_health/066_cordon_and_drain/) Taking a node out of service: cordon and drain
- [067](07_health/067_pod_disruption_budgets/) Pod disruption budgets: keeping enough pods during maintenance

**Quiz 7:** [8 challenges](07_health/quiz.sh) ([answers](07_health/quiz_answers.sh))

### Scheduling

- [068](08_scheduling/068_node_selectors/) Choosing nodes with labels and nodeSelector
- [069](08_scheduling/069_node_affinity/) Node affinity: richer rules for choosing nodes
- [070](08_scheduling/070_pod_affinity_and_anti_affinity/) Pod affinity and anti-affinity: placing pods near or apart
- [071](08_scheduling/071_taints_and_tolerations/) Taints and tolerations: keeping pods off a node
- [072](08_scheduling/072_topology_spread/) Spreading pods evenly
- [073](08_scheduling/073_priority_classes/) Priority and preemption

**Quiz 8:** [9 challenges](08_scheduling/quiz.sh) ([answers](08_scheduling/quiz_answers.sh))

### Namespaces and access control

- [074](09_access/074_namespaces.sh) Namespaces
- [075](09_access/075_resource_quotas/) Resource quotas: limits for a whole namespace
- [076](09_access/076_limit_ranges/) Limit ranges: defaults and maximums for each container
- [077](09_access/077_service_accounts/) Service accounts: identities for pods
- [078](09_access/078_roles_and_role_bindings/) Roles and role bindings: granting permissions
- [079](09_access/079_cluster_roles/) Cluster roles: permissions across the whole cluster
- [080](09_access/080_security_context/) Security context: running containers with fewer powers
- [081](09_access/081_pod_security_admission/) Pod Security Admission: rules for a whole namespace

**Quiz 9:** [10 challenges](09_access/quiz.sh) ([answers](09_access/quiz_answers.sh))

### Declarative files, Kustomize and your own images

- [082](10_packaging/082_apply_and_diff/) Files as the source of truth: apply and diff
- [083](10_packaging/083_kustomize_basics/) Kustomize: several files as one
- [084](10_packaging/084_kustomize_overlays/) One base, several variants: overlays
- [085](10_packaging/085_kustomize_generators/) Generating ConfigMaps and Secrets
- [086](10_packaging/086_your_own_image/) Running your own image
- [087](10_packaging/087_image_pull_policy/) When images are downloaded: imagePullPolicy

**Quiz 10:** [9 challenges](10_packaging/quiz.sh) ([answers](10_packaging/quiz_answers.sh))

### Helm

- [088](11_helm/088_first_chart/) A first Helm chart
- [089](11_helm/089_chart_values/) Choosing settings: values
- [090](11_helm/090_install_and_list/) Installing a chart
- [091](11_helm/091_upgrade_and_rollback/) Upgrading and rolling back a release
- [092](11_helm/092_chart_repositories.sh) Charts from a repository
- [093](11_helm/093_oci_charts/) Charts in an image registry (OCI)

**Quiz 11:** [10 challenges](11_helm/quiz.sh) ([answers](11_helm/quiz_answers.sh))

### Databases, caches and queues

- [094](12_databases/094_postgres/) PostgreSQL
- [095](12_databases/095_postgres_init_and_persistence/) Setting up a database, and keeping its data
- [096](12_databases/096_redis/) Redis
- [097](12_databases/097_redis_persistence_and_config/) Redis with a config file and a volume
- [098](12_databases/098_mariadb/) MariaDB
- [099](12_databases/099_mongodb/) MongoDB
- [100](12_databases/100_rabbitmq/) RabbitMQ
- [101](12_databases/101_memcached/) Memcached
- [102](12_databases/102_app_with_redis/) An app that uses Redis

**Quiz 12:** [10 challenges](12_databases/quiz.sh) ([answers](12_databases/quiz_answers.sh))

### Popular add-ons with Helm

- [103](13_addons/103_traefik_ingress/) An ingress controller: Traefik
- [104](13_addons/104_ingress_hosts_and_paths/) Routing by host and by path
- [105](13_addons/105_gateway_api/) The Gateway API
- [106](13_addons/106_cert_manager_tls/) Certificates for HTTPS: cert-manager
- [107](13_addons/107_metrics_server/) Measuring CPU and memory: metrics-server
- [108](13_addons/108_horizontal_pod_autoscaler/) Scaling on CPU use: the HorizontalPodAutoscaler
- [109](13_addons/109_prometheus/) Collecting metrics: Prometheus
- [110](13_addons/110_grafana/) Dashboards: Grafana

**Quiz 13:** [8 challenges](13_addons/quiz.sh) ([answers](13_addons/quiz_answers.sh))

### Troubleshooting

- [111](14_troubleshooting/111_reading_events/) Reading events
- [112](14_troubleshooting/112_crashloopbackoff.sh) CrashLoopBackOff: a program that keeps failing
- [113](14_troubleshooting/113_imagepullbackoff.sh) ImagePullBackOff: an image that cannot be pulled
- [114](14_troubleshooting/114_pending_pods/) Pending: a pod that finds no node
- [115](14_troubleshooting/115_kubectl_debug.sh) Debugging a running pod with kubectl debug
- [116](14_troubleshooting/116_debugging_services/) A Service that reaches nothing

**Quiz 14:** [9 challenges](14_troubleshooting/quiz.sh) ([answers](14_troubleshooting/quiz_answers.sh))

### Putting it together

- [117](15_projects/117_web_app_with_redis/) A web app with Redis
- [118](15_projects/118_kustomize_dev_and_prod/) The app in development and production, with Kustomize
- [119](15_projects/119_your_app_as_a_helm_chart/) The app as a Helm chart
- [120](15_projects/120_full_stack/) The whole stack: Traefik, the app and Redis

**Quiz 15:** [4 challenges](15_projects/quiz.sh) ([answers](15_projects/quiz_answers.sh))
