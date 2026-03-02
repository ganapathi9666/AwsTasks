resource "aws_s3_bucket" "Vamsi" {
  bucket = var.bucket_name

  tags = {
    Name = "Aruna-Terraform-State"
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.Vamsi.id

  versioning_configuration {
    status = "Enabled"
  }
}
