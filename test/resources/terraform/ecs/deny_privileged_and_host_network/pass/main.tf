resource "aws_ecs_task_definition" "pass_awsvpc_non_privileged" {
  family       = "compliant-awsvpc"
  network_mode = "awsvpc"

  container_definitions = jsonencode([
    {
      name       = "app"
      image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      privileged = false
    }
  ])
}

resource "aws_ecs_task_definition" "pass_defaults" {
  family = "compliant-defaults"

  container_definitions = jsonencode([
    {
      name  = "worker"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/worker@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}
