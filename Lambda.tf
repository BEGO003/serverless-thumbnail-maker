data "archive_file" "code" {
  type        = "zip"
  source_file = "src/lambda_function.py"
  output_path = "function.zip"
}

data "archive_file" "layer" {
  type        = "zip"
  source_dir  = "layer"
  output_path = "pillow.zip"
}

resource "aws_lambda_layer_version" "pillow" {
  layer_name          = var.layer_name
  filename            = data.archive_file.layer.output_path
  source_code_hash    = data.archive_file.layer.output_base64sha256
  compatible_runtimes = ["python3.13"]
}

resource "aws_lambda_function" "this" {
  function_name    = var.lambda_name
  role             = var.role_arn
  runtime          = "python3.13"
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.code.output_path
  source_code_hash = data.archive_file.code.output_base64sha256
  layers           = [aws_lambda_layer_version.pillow.arn]
  memory_size      = 512
  timeout          = 30

  environment {
    variables = {
      DEST_BUCKET = var.thumbs_bucket
      TOPIC_ARN   = aws_sns_topic.this.arn
    }
  }

  depends_on = [aws_s3_bucket_policy.source, aws_s3_bucket_policy.thumbs, aws_sns_topic_policy.this]
}

resource "aws_lambda_permission" "s3" {
  statement_id  = "AllowS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${var.source_bucket}"
}
