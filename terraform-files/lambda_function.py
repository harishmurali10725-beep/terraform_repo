import json
import boto3
import os

sns = boto3.client('sns')

def lambda_handler(event, context):
    try:
        records = event.get("Records", [])

        if not records:
            print("No S3 records found in event")
            return {
                "statusCode": 200,
                "body": "No S3 event triggered"
            }

        for record in records:
            s3 = record.get("s3", {})
            bucket = s3.get("bucket", {}).get("name", "unknown-bucket")
            key = s3.get("object", {}).get("key", "unknown-file")
            size = s3.get("object", {}).get("size", 0)

            message = {
                "notification": "New file uploaded to S3",
                "bucket": bucket,
                "file": key,
                "size_bytes": size
            }

            sns_topic_arn = os.environ.get("SNS_TOPIC_ARN")

            if sns_topic_arn:
                sns.publish(
                    TopicArn=sns_topic_arn,
                    Subject="S3 Upload Notification",
                    Message=json.dumps(message, indent=2)
                )
                print("SNS notification sent")

        return {
            "statusCode": 200,
            "body": "Lambda executed successfully"
        }

    except Exception as e:
        print(f"Error: {str(e)}")

        return {
            "statusCode": 500,
            "body": str(e)
        }