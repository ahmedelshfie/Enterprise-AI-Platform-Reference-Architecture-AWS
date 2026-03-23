import json
import os

def handler(event, context):
    return {
        "statusCode": 200,
        "headers": {
            "content-type": "application/json"
        },
        "body": json.dumps(
            {
                "message": "Enterprise AI Platform ingress Lambda is running.",
                "environment": os.getenv("ENVIRONMENT", "unknown"),
                "requestContext": event.get("requestContext", {}),
            }
        ),
    }
