# Security group for the database: MySQL only from the app tier
resource "aws_security_group" "db" {
  name        = "${local.name_prefix}-db-sg"
  description = "DB tier - MySQL only from the app tier"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from app tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "${local.name_prefix}-db-sg"
  }
}
