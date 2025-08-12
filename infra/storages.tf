resource "aws_s3_bucket" "faker_bucket" {
  bucket = "faker-demo-store"

  tags = {
    Name        = "Faker Storage"
    Environment = "Dev"
  }
}