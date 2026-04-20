{{/*
_helpers.tpl: 여러 템플릿에서 공통으로 쓰이는 값을 함수처럼 정의.
중복 제거 목적. 이름이나 라벨이 바뀌면 여기 한 곳만 수정하면 됨.
*/}}

{{/*
Chart 이름
*/}}
{{- define "task-manager.name" -}}
{{- .Chart.Name }}
{{- end }}

{{/*
Full 이름: release명이 chart명을 이미 포함하면 release명만 사용 (중복 방지).
예: release=task-manager, chart=task-manager → "task-manager" (task-manager-task-manager 방지)
예: release=my-app, chart=task-manager → "my-app-task-manager"
*/}}
{{- define "task-manager.fullname" -}}
{{- if contains .Chart.Name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
공통 labels: app.kubernetes.io 표준 label 세트.
표준 label을 쓰는 이유: kubectl, Helm, 모니터링 도구들이 이 label을 기준으로 리소스를 식별.
*/}}
{{- define "task-manager.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{ include "task-manager.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels: Deployment의 selector와 Service의 selector에서 사용.
Pod을 식별하는 최소한의 label. labels 전체보다 좁은 범위.
*/}}
{{- define "task-manager.selectorLabels" -}}
app.kubernetes.io/name: {{ include "task-manager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
