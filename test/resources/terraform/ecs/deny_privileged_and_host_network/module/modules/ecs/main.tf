resource "aws_ecs_task_definition" "module_task" {
  family       = "module-compliant-task"
  network_mode = "awsvpc"

  container_definitions = jsonencode([
    {
      name       = "api"
      image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/api@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      privileged = false
    }
  ])
}
