resource "aws_lb" "Aruna" {
  name               = var.alb_name
  load_balancer_type = "application"
  subnets            = var.subnet_ids
  security_groups    = [var.sg_id]

  tags = {
    Name = "vamsi-alb"
  }
}

resource "aws_lb_target_group" "app1" {
  name     = "${var.tg_name}-app1"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}

resource "aws_lb_target_group" "app2" {
  name     = "${var.tg_name}-app2"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}


resource "aws_lb_listener" "Aruna" {
  load_balancer_arn = aws_lb.Aruna.arn
  port              = 80
  protocol          = "HTTP"

 default_action {
  type = "fixed-response"

  fixed_response {
    content_type = "text/plain"
    message_body = "Invalid Path"
    status_code  = "404"
  }
}

}

resource "aws_lb_target_group_attachment" "app1_attach" {
  target_group_arn = aws_lb_target_group.app1.arn
  target_id        = var.instance_ids[0]
  port             = 80
}

resource "aws_lb_target_group_attachment" "app2_attach" {
  target_group_arn = aws_lb_target_group.app2.arn
  target_id        = var.instance_ids[1]
  port             = 80
}

resource "aws_lb_listener_rule" "app1_rule" {
  listener_arn = aws_lb_listener.Aruna.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app1.arn
  }

  condition {
    path_pattern {
      values = ["/app1*"]
    }
  }
}

resource "aws_lb_listener_rule" "app2_rule" {
  listener_arn = aws_lb_listener.Aruna.arn
  priority     = 200

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app2.arn
  }

  condition {
    path_pattern {
      values = ["/app2*"]
    }
  }
}

