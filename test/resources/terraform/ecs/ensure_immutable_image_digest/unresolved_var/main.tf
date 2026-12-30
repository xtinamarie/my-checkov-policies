variable "container_image" {
  type        = string
  description = "Image URI without default to test unresolved variable behavior"
}

resource "aws_ecs_task_definition" "unresolved_var_task" {
  family = "unresolved-var-task"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = var.container_image
    }
  ])
}
