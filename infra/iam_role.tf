
resource "aws_iam_role" "redshift_role" {
  name = "test_role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    tag-key = "ReadFromS3Role"
  }
}

# Role Policy
resource "aws_iam_policy" "read_from_s3" {
  name        = "read_from_s3"
  description = "An S3 GET access policy"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:Get*"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

# Role  Attachment
resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = aws_iam_policy.read_from_s3.arn
}