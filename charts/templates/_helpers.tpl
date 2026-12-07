{{- define "secobserve-wrapper.activeProfile" -}}
{{- dig "activeProfile" "" (.Values.global | default dict) | default .Values.activeProfile -}}
{{- end -}}

{{- define "secobserve-wrapper.labels" -}}
app.kubernetes.io/name: secobserve
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{- end -}}
