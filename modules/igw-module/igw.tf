resource "aws_internet_gateway" "Aruna" {
  vpc_id = var.vpc_id

  tags = {
    Name = var.igw_name
  }
}
