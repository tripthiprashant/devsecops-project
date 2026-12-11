# Application Load Balancer Module
# Creates ALB, target group, and health checks
# Distributes traffic across application servers in multiple AZs

# ===========================
# Application Load Balancer
# ===========================
resource "aws_lb" "main" {
  name_prefix        = substr("${var.project_name}-${var.environment}", 0, 6)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection       = false
  enable_http2                     = true
  enable_cross_zone_load_balancing = true

  tags = {
    Name = "${var.project_name}-${var.environment}-alb"
  }
}

# ===========================
# Target Group
# ===========================
resource "aws_lb_target_group" "app" {
  name_prefix = substr("${var.project_name}", 0, 6)
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  # Health check configuration
  health_check {
    enabled             = true
    path                = var.health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    interval            = var.health_check_interval
    timeout             = var.health_check_timeout
    healthy_threshold   = var.healthy_threshold
    unhealthy_threshold = var.unhealthy_threshold
    matcher             = "200-299"
  }

  # Deregistration delay
  deregistration_delay = 30

  # Stickiness configuration (optional)
  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = false
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-tg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ===========================
# Target Group Attachments
# ===========================
resource "aws_lb_target_group_attachment" "app" {
  for_each = {
    for index in range(var.app_instance_count) :
    tostring(index) => index
  }

  target_group_arn = aws_lb_target_group.app.arn
  target_id        = var.app_instance_ids[each.value]
  port             = var.app_port
}

# ===========================
# ALB Listener (HTTP)
# ===========================
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-http-listener"
  }
}

# Note: For production, add HTTPS listener with SSL certificate
# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.main.arn
#   port              = "443"
#   protocol          = "HTTPS"
#   ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
#   certificate_arn   = var.certificate_arn
#
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.app.arn
#   }
# }
