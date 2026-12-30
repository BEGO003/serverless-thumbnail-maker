# The buckets already exist (the lab blocks managing them with aws_s3_bucket)
resource "aws_s3_bucket_policy" "source" {
  bucket = var.source_bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = var.role_arn }
      Action    = "s3:GetObject"
      Resource  = "arn:aws:s3:::${var.source_bucket}/*"
    }]
  })
}

resource "aws_s3_bucket_policy" "thumbs" {
  bucket = var.thumbs_bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = var.role_arn }
      Action    = ["s3:PutObject", "s3:GetObject"]
      Resource  = "arn:aws:s3:::${var.thumbs_bucket}/*"
    }]
  })
}

resource "aws_s3_bucket_notification" "upload" {
  bucket = var.source_bucket

  lambda_function {
    lambda_function_arn = aws_lambda_function.this.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.s3]
}
