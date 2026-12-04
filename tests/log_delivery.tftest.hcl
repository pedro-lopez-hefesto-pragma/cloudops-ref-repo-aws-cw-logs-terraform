# Log delivery v2 opcional: delivery source -> delivery -> delivery destination.

mock_provider "aws" {
  mock_resource "aws_cloudwatch_log_delivery_destination" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:delivery-destination:mock"
    }
  }
}

variables {
  client      = "pragma"
  project     = "challenge-gen"
  environment = "dev"
}

run "entrega_completa" {
  command = apply

  providers = {
    aws.project = aws
  }

  variables {
    log_delivery_source_config = {
      "cdn" = {
        log_type        = "ACCESS_LOGS"
        resource_arn    = "arn:aws:cloudfront::123456789012:distribution/EXAMPLE"
        additional_tags = { Purpose = "access-logs" }
      }
    }
    log_delivery_destination_config = {
      "s3" = {
        name_override            = "nombre-destino"
        output_format            = "json"
        destination_resource_arn = "arn:aws:s3:::mi-bucket/cloudfront"
      }
    }
    log_delivery_config = {
      "cdn-s3" = {
        delivery_source_key      = "cdn"
        delivery_destination_key = "s3"
        record_fields            = ["date", "time"]
      }
    }
  }

  assert {
    condition     = aws_cloudwatch_log_delivery_source.this["cdn"].name == "pragma-challenge-gen-dev-ds-cdn" && jsonencode(aws_cloudwatch_log_delivery_source.this["cdn"].tags) == jsonencode({ Name = "pragma-challenge-gen-dev-ds-cdn", Purpose = "access-logs" })
    error_message = "Delivery source incorrecto."
  }

  assert {
    condition     = aws_cloudwatch_log_delivery_destination.this["s3"].name == "nombre-destino" && aws_cloudwatch_log_delivery_destination.this["s3"].output_format == "json"
    error_message = "Delivery destination incorrecto."
  }

  assert {
    condition     = aws_cloudwatch_log_delivery.this["cdn-s3"].delivery_source_name == "pragma-challenge-gen-dev-ds-cdn" && jsonencode(sort(tolist(aws_cloudwatch_log_delivery.this["cdn-s3"].record_fields))) == jsonencode(["date", "time"])
    error_message = "Delivery incorrecto."
  }

  assert {
    condition     = jsonencode(output.log_delivery_source_names) == jsonencode({ "cdn" = "pragma-challenge-gen-dev-ds-cdn" })
    error_message = "Output log_delivery_source_names incorrecto."
  }
}

run "sin_delivery_por_defecto" {
  command = plan

  providers = {
    aws.project = aws
  }

  assert {
    condition     = length(aws_cloudwatch_log_delivery.this) + length(aws_cloudwatch_log_delivery_source.this) + length(aws_cloudwatch_log_delivery_destination.this) == 0
    error_message = "Sin configuración no debe crearse ningún recurso de log delivery."
  }
}

run "claves_inexistentes_rechazadas" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    log_delivery_config = {
      "x" = {
        delivery_source_key      = "no"
        delivery_destination_key = "no"
      }
    }
  }

  expect_failures = [var.log_delivery_config]
}
