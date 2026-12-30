variable "ecs_network_mode" {
  type        = string
  description = "Network mode without default to test unresolved variable behavior"
}

resource "aws_ecs_task_definition" "unresolved_var_task" {
  family       = "unresolved-var-task"
  network_mode = var.ecs_network_mode

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}
