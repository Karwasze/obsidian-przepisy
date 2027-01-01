{{- define "przepisy.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "przepisy.fullname" -}}
{{- if contains (include "przepisy.name" .) .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name (include "przepisy.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "przepisy.labels" -}}
app.kubernetes.io/name: {{ include "przepisy.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{/* Where the database is: a folder on the node, or the claim. */}}
{{- define "przepisy.dataVolume" -}}
{{- if .Values.persistence.hostPath -}}
hostPath:
  path: {{ .Values.persistence.hostPath }}
  type: DirectoryOrCreate
{{- else -}}
persistentVolumeClaim:
  claimName: {{ include "przepisy.fullname" . }}-data
{{- end -}}
{{- end -}}

{{- define "przepisy.selectorLabels" -}}
app.kubernetes.io/name: {{ include "przepisy.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
