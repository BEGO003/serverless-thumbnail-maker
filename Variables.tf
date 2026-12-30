variable "region" {
  description = "The AWS region"
  type        = string
  default     = "us-east-1"
}
variable "source_bucket" {
  description = "The bucket for the source images"
  type        = string
}
variable "thumbs_bucket" {
  description = "The bucket for the thumbnails"
  type        = string
}
variable "sns_topic_name" {
  description = "The name of the SNS topic"
  type        = string
}
variable "email" {
  description = "The email that receives the link"
  type        = string
}
variable "lambda_name" {
  description = "The name of the Lambda function"
  type        = string
}
variable "layer_name" {
  description = "The name of the Pillow layer"
  type        = string
}
variable "role_arn" {
  description = "The ARN of the existing Lambda role"
  type        = string
}
