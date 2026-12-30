# Fails: single privileged container (catches bug in built-in CKV_AWS_334 which checks "privilege")
resource "aws_ecs_task_definition" "fail_privileged_container" {
  family       = "noncompliant-privileged"
  network_mode = "awsvpc"

  container_definitions = jsonencode([
    {
      name       = "app"
      image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      privileged = true
    }
  ])
}

# Fails: multi-container task where sidecar runs privileged
resource "aws_ecs_task_definition" "fail_mixed_privileged" {
  family       = "noncompliant-mixed-privileged"
  network_mode = "bridge"

  container_definitions = jsonencode([
    {
      name       = "app"
      image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      privileged = false
    },
    {
      name       = "agent"
      image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/agent@sha256:abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789"
      privileged = true
    }
  ])
}

# Fails: uses host network mode exposing host interfaces and local IMDS directly
resource "aws_ecs_task_definition" "fail_host_network" {
  family       = "noncompliant-host-network"
  network_mode = "host"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}
