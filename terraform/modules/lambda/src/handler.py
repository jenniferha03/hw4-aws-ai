import json


def handler(event, context):
    """Sample Lambda behind API Gateway - Hello World"""
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "message": "ok",
            "path": event.get("path"),
        }),
    }
