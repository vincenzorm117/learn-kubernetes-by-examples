# 089: Choosing settings: values
#
# A chart's values.yaml holds its default settings. You change them when
# you render or install the chart: --set changes one setting (a dot goes one
# level deeper, as in service.port), and -f reads a whole file of them. When
# several are given, later ones win, and --set wins over -f.
#
# Templates can do more than fill in a value. `if` includes a part only
# when a setting is true, `quote` puts quotes around a value, and `default`
# supplies one when the setting is missing. --show-only renders one template
# of the chart.
#
# Run: ./run 89

helm show values hello
helm template demo hello
helm template demo hello --set replicas=2 --show-only templates/deployment.yaml
helm template demo hello -f prod-values.yaml
helm template demo hello -f prod-values.yaml --set service.port=8080 --show-only templates/service.yaml

# A --set needs a value after the name.
# helm template demo hello --set replicas  # ERROR: key "replicas" has no value

# TRY IT: what does `--set message=` (an empty message) give, and what does
# `--set color=`?
