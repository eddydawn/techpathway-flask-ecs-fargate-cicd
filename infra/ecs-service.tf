
# ECS Fargate Service
resource "aws_ecs_service" "app" {
  name            = "tech-challenge-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  launch_type     = "FARGATE"

  # Start with zero tasks.
  # GitHub Actions will deploy the application later.
  desired_count = 0

  network_configuration {
    subnets = [
      aws_subnet.public_1.id,
      aws_subnet.public_2.id
    ]

    security_groups  = [aws_security_group.ecs_tasks.id]
    assign_public_ip = true
  }

  # Connect the Flask container to the ALB target group.
  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "tech-challenge-1"
    container_port   = 3000
  }

  # Ensure the ALB listener exists before creating the service.
  depends_on = [
    aws_lb_listener.app
  ]

  tags = {
    Name        = "tech-challenge-service"
    Environment = "challenge"
  }
}
