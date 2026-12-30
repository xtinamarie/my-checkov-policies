resource "aws_ecs_task_definition" "pass_single_digest" {
  family = "compliant-single-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}

resource "aws_ecs_task_definition" "pass_multi_digest" {
  family = "compliant-multi-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789"
    },
    {
      name  = "envoy"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/envoy@sha256:fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210"
    }
  ])
}

resource "aws_ecs_task_definition" "pass_tag_and_digest" {
  family = "compliant-tag-and-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app:v1.4.2@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}
