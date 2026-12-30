# AWS Serverless Thumbnail Maker

Upload an image to S3, get a thumbnail, and receive a download link by email. Built with Terraform.

![Architecture](architecture.jpeg)

## How it works
1. A user uploads a `.jpg` or `.png` to the source S3 bucket.
2. The S3 event triggers a Lambda function (Python 3.13).
3. Lambda creates a thumbnail (max 200×200 px) and saves it to the thumbnails bucket.
4. Lambda publishes a pre-signed URL to an SNS topic.
5. SNS emails the link to the subscriber. It is valid for up to 15 minutes.

## Project structure
| File | Purpose |
|---|---|
| `src/lambda_function.py` | Lambda code |
| `Provider.tf` | AWS provider |
| `Variables.tf` | Input variables |
| `S3.tf` | Bucket policies and upload trigger |
| `Sns.tf` | Topic, subscription and topic policy |
| `Lambda.tf` | Pillow layer, function and permission |

## Prerequisites
- Terraform, Python 3 with pip, and AWS credentials
- Two existing S3 buckets (source and thumbnails) in the deployment region
- An existing Lambda execution role with CloudWatch Logs permissions

The buckets and role are created outside Terraform because the lab account used for this project restricts those operations.

## Deploy
1. Copy the example variables file and fill in your values:

       cp terraform.tfvars.example terraform.tfvars

2. Build the Pillow layer:

       pip install pillow --target layer/python --platform manylinux2014_x86_64 --platform manylinux_2_28_x86_64 --python-version 3.13 --only-binary=:all:

3. Deploy:

       terraform init
       terraform apply

4. Confirm the subscription email from SNS.

## Test
Upload an image to the source bucket. Check the thumbnails bucket for `thumb-<filename>` and your inbox for the link.

## Clean up
Run `terraform destroy`, then empty and delete the two buckets.
