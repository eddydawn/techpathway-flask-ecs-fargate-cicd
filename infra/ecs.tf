
# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "tech-challenge-cluster"

  tags = {
    Name        = "tech-challenge-cluster"
    Environment = "challenge"
  }
}

# CloudWatch log group for application logs
resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/tech-challenge-1"
  retention_in_days = 7

  tags = {
    Name = "tech-challenge-logs"
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "app" {
  family                   = "tech-challenge-1"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  cpu    = "256"
  memory = "512"

  execution_role_arn = aws_iam_role.ecs_execution_role.arn

  # Match the ARM64 image built on your MacBook M1
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([
    {
      name      = "tech-challenge-1"
      image     = "${aws_ecr_repository.app.repository_url}:latest"
      essential = true

      portMappings = [
        {
          containerPort = 3000
          hostPort      = 3000
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = "us-east-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }

      healthCheck = {
        command = [
          "CMD-SHELL",
          "python -c \"import urllib.request; urllib.request.urlopen('http://localhost:3000/health')\" || exit 1"
        ]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 15
      }
    }
  ])

  tags = {
    Name        = "tech-challenge-task"
    Environment = "challenge"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution_policy
  ]
}
