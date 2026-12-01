{{- define "decap-cms.tenantsConfigMapName" -}}{{- default (include "m11s-common.fullname" .) .Values.existingTenantsConfigMap -}}{{- end -}}
{{- define "decap-cms.validateTenantsSource" -}}{{- if and .Values.existingTenantsConfigMap .Values.existingTenantsPersistentVolumeClaim -}}{{- fail "only one of existingTenantsConfigMap or existingTenantsPersistentVolumeClaim can be set" -}}{{- end -}}{{- end -}}
{{- define "decap-cms.nginxConfig" -}}{{- include (print $.Template.BasePath "/nginx-config.yaml") . -}}{{- end -}}
{{- define "decap-cms.httpRouteHostnames" -}}{{- toYaml (.Values.httpRoute.hostnames | default list) -}}{{- end -}}
