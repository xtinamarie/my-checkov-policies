# Fails: uses mutable :latest tag
resource "aws_ecs_task_definition" "fail_latest_tag" {
  family = "noncompliant-latest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app:latest"
    }
  ])
}

# Fails: uses mutable version tag without SHA256 digest
resource "aws_ecs_task_definition" "fail_mutable_version_tag" {
  family = "noncompliant-version-tag"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app:v1.4.2"
    }
  ])
}

# Fails: multi-container definition where one container pins digest and sidecar uses mutable tag
resource "aws_ecs_task_definition" "fail_mixed_containers" {
  family = "noncompliant-mixed"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    },
    {
      name  = "sidecar"
      image = "fluent/fluent-bit:latest"
    }
  ])
}

# Fails: truncated SHA256 digest (fewer than 64 hex chars)
resource "aws_ecs_task_definition" "fail_short_digest" {
  family = "noncompliant-short-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789abcdef"
    }
  ])
}

# Fails: uppercase hex digest (OCI image digest spec requires lowercase [0-9a-f]{64})
resource "aws_ecs_task_definition" "fail_uppercase_digest" {
  family = "noncompliant-uppercase-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app@sha256:0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF"
    }
  ])
}

# Fails: digest missing image/repository name prefix before @sha256
resource "aws_ecs_task_definition" "fail_missing_repo_digest" {
  family = "noncompliant-missing-repo-digest"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  ])
}
