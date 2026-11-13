
# IAM role that ECS uses to start and manage containers
resource "aws_iam_role" "ecs_execution_role" {
  name = "tech-challenge-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "tech-challenge-ecs-execution-role"
    Environment = "challenge"
  }
}

# Attach AWS-managed permissions for pulling images and sending logs
resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role = aws_iam_role.ecs_execution_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
