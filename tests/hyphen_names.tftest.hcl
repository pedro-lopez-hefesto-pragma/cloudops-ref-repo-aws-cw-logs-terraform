# client y project aceptan guiones (no al inicio ni al final); el largo máximo no cambia.

mock_provider "aws" {}

variables {
  environment = "dev"
  log_group_config = {
    "app" = {}
  }
}

run "project_con_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "my-co"
    project = "challenge-gen"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "my-co-challenge-gen-dev-lg-app"
    error_message = "El nombre no incluye client y project con guion."
  }
}

run "largo_maximo_con_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "abcd-fghi9"
    project = "abcdefghij-lmno"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "abcd-fghi9-abcdefghij-lmno-dev-lg-app"
    error_message = "Los valores de largo máximo deben ser válidos."
  }
}

run "valores_sin_guion_siguen_validos" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "a"
    project = "b"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "a-b-dev-lg-app"
    error_message = "Un solo carácter debe seguir siendo válido."
  }
}

run "guion_al_inicio_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "-pragma"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "guion_al_final_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "sopp-"
  }

  expect_failures = [var.project]
}

run "mayusculas_rechazadas" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "Sopp"
  }

  expect_failures = [var.project]
}

run "largo_excedido_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "abcd-fghi90"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "underscore_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "so_pp"
  }

  expect_failures = [var.project]
}
