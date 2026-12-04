# Changelog

## [Unreleased]

## [1.1.0]
### Added
- `metric_filter_config` (opcional): `aws_cloudwatch_log_metric_filter` sobre un log group del módulo (`log_group_key`) o externo (`log_group_name`), con `name_override`, `pattern` y `metric_transformation` (`name`, `namespace`, `value`, `default_value`, `unit`, `dimensions`). Nombre por defecto: `<client>-<project>-<environment>-mf-<clave>`. Output `metric_filter_names`.
- `log_delivery_source_config`, `log_delivery_destination_config` y `log_delivery_config` (opcionales): `aws_cloudwatch_log_delivery_source`, `aws_cloudwatch_log_delivery_destination` y `aws_cloudwatch_log_delivery` (log delivery v2). Nombres por defecto: `...-ds-<clave>` y `...-dd-<clave>`. Outputs `log_delivery_source_names`, `log_delivery_destination_arns` y `log_delivery_ids`.
- Tests con `terraform test` y `mock_provider` en `tests/` (retrocompatibilidad con v1.0.0, nombres con guion, metric filters y log delivery).

### Changed
- `client` y `project` aceptan guiones (minúsculas, números y guiones, sin guion al inicio ni al final). El largo máximo no cambia (10 y 15 caracteres), igual que en `cloudwatch-alarms`.

### Compatibilidad
- Sin cambios para consumidores existentes: las variables nuevas tienen default `{}` y no crean recursos; los valores de `client` y `project` que ya eran válidos siguen siéndolo y producen exactamente los mismos nombres y claves de `for_each`. No se renombra ni elimina ninguna variable, recurso ni output, y no cambian `required_version` ni la versión mínima del provider.

## [1.0.0]
### Added
- Log groups de CloudWatch con retención obligatoria (por defecto 90 días), KMS opcional, clase de log y protección contra eliminación.
- Políticas de recursos de CloudWatch Logs (ámbito cuenta y región) opcionales, con condiciones `aws:SourceAccount` y `aws:SourceArn`.
