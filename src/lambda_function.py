import io
import os
from urllib.parse import unquote_plus

import boto3
from botocore.config import Config
from PIL import Image, ImageOps

REGION = os.environ["AWS_REGION"]
s3 = boto3.client(
    "s3",
    region_name=REGION,
    endpoint_url=f"https://s3.{REGION}.amazonaws.com",
    config=Config(signature_version="s3v4"),
)
sns = boto3.client("sns")

DEST_BUCKET = os.environ["DEST_BUCKET"]
TOPIC_ARN = os.environ["TOPIC_ARN"]
FORMATS = {".jpg": "JPEG", ".jpeg": "JPEG", ".png": "PNG"}


def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])
        fmt = FORMATS.get(os.path.splitext(key)[1].lower())
        if not fmt:
            print(f"Skipping unsupported file: {key}")
            continue

        body = s3.get_object(Bucket=bucket, Key=key)["Body"].read()
        image = ImageOps.exif_transpose(Image.open(io.BytesIO(body)))
        image.thumbnail((200, 200))
        buffer = io.BytesIO()
        image.save(buffer, fmt)

        thumb_key = f"thumb-{key}"
        s3.put_object(Bucket=DEST_BUCKET, Key=thumb_key, Body=buffer.getvalue(),
                      ContentType=f"image/{fmt.lower()}")

        url = s3.generate_presigned_url(
            "get_object",
            Params={"Bucket": DEST_BUCKET, "Key": thumb_key},
            ExpiresIn=900,
        )
        sns.publish(
            TopicArn=TOPIC_ARN,
            Subject="Your thumbnail is ready",
            Message=f"File: {key}\nDownload (valid 15 minutes):\n{url}",
        )
