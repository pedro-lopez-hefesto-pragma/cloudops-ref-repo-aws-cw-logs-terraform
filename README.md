# AWS CloudWatch Logs Terraform Module

Crea log groups de CloudWatch con retención obligatoria y, de forma opcional, políticas de recursos de CloudWatch Logs que permiten a un servicio (WAF, Route 53, etc.) escribir en ellos, metric filters y entregas de logs (log delivery v2).

## Recursos

- `aws_cloudwatch_log_group`
- `aws_cloudwatch_log_resource_policy` (opcional, ámbito cuenta y región)
- `aws_cloudwatch_log_metric_filter` (opcional)
- `aws_cloudwatch_log_delivery_source`, `aws_cloudwatch_log_delivery_destination` y `aws_cloudwatch_log_delivery` (opcionales, log delivery v2)

## Uso

```hcl
module "cw_logs" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-cw-logs-terraform.git?ref=v1.1.0"

  providers = {
    aws.project = aws.principal
  }

  client      = "pragma"
  project     = "sopp"
  environment = "dev"

  log_group_config = {
    "waf-regional" = {
      name_prefix       = "aws-waf-logs-"   # WAF exige este prefijo
      retention_in_days = 90
    }
  }

  resource_policy_config = {
    "waf" = {
      policy_name        = "pragma-sopp-dev-waf-logs"
      service_principals = ["delivery.logs.amazonaws.com"]
      log_group_keys     = ["waf-regional"]
      source_account_ids = ["123456789012"]
    }
  }

  # Metric filter sobre un log group del módulo (log_group_key) o externo (log_group_name)
  metric_filter_config = {
    "waf-bloqueos" = {
      log_group_key = "waf-regional"
      pattern       = "BLOCK"
      metric_transformation = {
        name          = "WafBloqueos"
        namespace     = "pragma/sopp/dev"
        value         = "1"
        default_value = "0"
      }
    }
    "lambda-errores" = {
      log_group_name = "/aws/lambda/mi-funcion"   # log group que no crea este módulo
      pattern        = "\"ERROR\""
      metric_transformation = {
        name      = "LambdaErrores"
        namespace = "pragma/sopp/dev"
        value     = "1"
      }
    }
  }

  # Log delivery v2: fuente -> entrega -> destino
  log_delivery_source_config = {
    "cdn" = { log_type = "ACCESS_LOGS", resource_arn = "arn:aws:cloudfront::123456789012:distribution/EXAMPLE" }
  }
  log_delivery_destination_config = {
    "s3" = { output_format = "json", destination_resource_arn = "arn:aws:s3:::mi-bucket/cloudfront" }
  }
  log_delivery_config = {
    "cdn-s3" = { delivery_source_key = "cdn", delivery_destination_key = "s3" }
  }
}
```

Nombre del log group: `<name_prefix><client>-<project>-<environment>-lg-<clave>`, o `name_override` tal cual cuando el servicio impone el nombre. Metric filters: `<client>-<project>-<environment>-mf-<clave>`; delivery sources y destinations: `...-ds-<clave>` y `...-dd-<clave>` (todos admiten `name_override`).

## Inputs

| Nombre | Descripción | Tipo | Por defecto |
|---|---|---|---|
| `client` | Cliente (minúsculas, números y guiones; sin guion al inicio ni al final; máx. 10) | `string` | requerido |
| `project` | Proyecto (minúsculas, números y guiones; sin guion al inicio ni al final; máx. 15) | `string` | requerido |
| `environment` | `dev`, `qa`, `staging`, `pdn`, `prod` | `string` | requerido |
| `log_group_config` | Mapa de log groups (ver campos abajo) | `map(object)` | `{}` |
| `resource_policy_config` | Mapa de políticas de recursos | `map(object)` | `{}` |
| `metric_filter_config` | Mapa de metric filters | `map(object)` | `{}` |
| `log_delivery_source_config` | Mapa de delivery sources (log delivery v2) | `map(object)` | `{}` |
| `log_delivery_destination_config` | Mapa de delivery destinations (log delivery v2) | `map(object)` | `{}` |
| `log_delivery_config` | Mapa de deliveries (fuente -> destino) | `map(object)` | `{}` |

Campos de `log_group_config`: `name_override`, `name_prefix`, `retention_in_days` (90), `kms_key_id` (null), `log_group_class` (`STANDARD`), `deletion_protection_enabled` (false), `skip_destroy` (false), `additional_tags`.

Campos de `resource_policy_config`: `policy_name`, `service_principals`, `log_group_keys`, `actions` (`CreateLogStream`, `PutLogEvents`), `source_account_ids`, `source_arn_pattern`.

Campos de `metric_filter_config`: `name_override`, `log_group_key` (clave de `log_group_config`) o `log_group_name` (log group externo; uno solo de los dos), `pattern`, `metric_transformation` (`name`, `namespace`, `value`, `default_value`, `unit`, `dimensions`; `default_value` y `dimensions` no se combinan).

Campos de `log_delivery_source_config`: `name_override`, `log_type`, `resource_arn`, `additional_tags`. De `log_delivery_destination_config`: `name_override`, `output_format`, `destination_resource_arn`, `additional_tags`. De `log_delivery_config`: `delivery_source_key`, `delivery_destination_key`, `field_delimiter`, `record_fields`, `additional_tags`.

## Outputs

| Nombre | Descripción |
|---|---|
| `log_group_arns` | ARN por clave (sin el sufijo `:*`) |
| `log_group_names` | Nombre por clave |
| `all_log_group_arns` | Lista de ARN |
| `resource_policy_names` | Nombre de las políticas de recursos creadas |
| `metric_filter_names` | Nombre de los metric filters creados, por clave |
| `log_delivery_source_names` | Nombre de los delivery sources creados, por clave |
| `log_delivery_destination_arns` | ARN de los delivery destinations creados, por clave |
| `log_delivery_ids` | ID de los log deliveries creados, por clave |

## Requisitos

| Nombre | Versión |
|---|---|
| terraform | >= 1.9.0 |
| aws (alias `aws.project`) | >= 6.20.0 |

## Cumplimiento (PC-IAC)

| Regla | Cómo se aplica |
|---|---|
| 001 | Estructura de archivos del módulo y de `sample/` |
| 002 | Variables tipadas con `description` y `validation`; colecciones como `map(object)` |
| 003 | Nombre construido en `locals.tf` con el prefijo de gobernanza |
| 004 | `tags = merge({ Name = ... }, additional_tags)`; `default_tags` en el Root |
| 005 / 006 | Alias consumidor `aws.project` y versiones en `versions.tf`; sin backend |
| 007 / 014 | Outputs granulares (ARN, nombre) con splat |
| 010 | `for_each` sobre mapas |
| 020 | Retención obligatoria (0 no permitido), KMS opcional validado y política de recursos con condición de cuenta |
| 023 | El módulo solo crea recursos de CloudWatch Logs: log groups, políticas de recursos, metric filters y log delivery (sin roles IAM ni alarmas) |
| 026 | `sample/` con el flujo tfvars -> variables -> locals -> main |

## Pruebas

```bash
terraform init -backend=false && terraform test
```

Los tests de `tests/` usan `mock_provider "aws"`: no requieren credenciales ni crean recursos.

## Decisiones de diseño

- **Retención obligatoria.** No se permite `0` (infinita), para cumplir `LOG-MIN-002` del framework de observabilidad.
- **Política de recursos.** Es opcional y de ámbito cuenta y región: AWS permite 10 por región. Se recomienda `source_account_ids` para limitar quién puede escribir.
- **KMS opcional.** Se valida el formato del ARN. Si la clave no concede permisos al servicio de logs, la creación falla.
- **Nombres.** `name_override` cubre los casos en que el servicio fija el nombre (por ejemplo `/aws/lambda/...`). No se combina con `name_prefix`.
- **Metric filters.** `log_group_key` apunta a un log group del módulo (crea dependencia implícita); `log_group_name` permite filtros sobre log groups que gestiona otro módulo (por ejemplo `/aws/lambda/...`). Las alarmas sobre las métricas se crean con el módulo de alarmas.
- **Log delivery v2.** Es opcional y no crea políticas de bucket ni roles: los permisos del destino se gestionan en el Root. Para CloudFront, los recursos deben estar en `us-east-1`.
- **Nombres con guion.** `client` y `project` aceptan guiones; los valores sin guion producen los mismos nombres que en v1.0.0.
- **Gobernanza.** El módulo recibe `client`, `project` y `environment` para construir el nombre, igual que los demás módulos de referencia de la organización (`iam`, `waf`).
