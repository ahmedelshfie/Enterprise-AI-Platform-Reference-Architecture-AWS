import json
import os
import logging
from typing import Any, Dict

# Configure structured logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)


def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Enterprise AI Platform ingress Lambda handler.
    
    Args:
        event: API Gateway event object
        context: Lambda context object
    
    Returns:
        API Gateway response object
    """
    try:
        environment = os.getenv("ENVIRONMENT", "unknown")
        request_context = event.get("requestContext", {})
        
        # Log request details for auditing
        logger.info(json.dumps({
            "event": "request_received",
            "environment": environment,
            "request_id": context.aws_request_id if context else "unknown",
            "source_ip": request_context.get("identity", {}).get("sourceIp", "unknown"),
            "http_method": request_context.get("httpMethod", "unknown"),
            "path": request_context.get("path", "unknown"),
        }))
        
        # Validate input - check for required fields
        if not isinstance(event, dict):
            logger.warning("Invalid event type received")
            return create_response(400, {"error": "Invalid request format"})
        
        return create_response(200, {
            "message": "Enterprise AI Platform ingress Lambda is running.",
            "environment": environment,
            "requestContext": {
                "requestId": request_context.get("requestId", "unknown"),
                "accountId": request_context.get("accountId", "unknown"),
            },
            "timestamp": context.invoked_function_arn if context else "unknown",
        })
        
    except Exception as e:
        logger.error(json.dumps({
            "event": "lambda_error",
            "error_type": type(e).__name__,
            "error_message": str(e),
        }), exc_info=True)
        
        return create_response(500, {"error": "Internal server error"})


def create_response(status_code: int, body: Dict[str, Any]) -> Dict[str, Any]:
    """Create a properly formatted API Gateway response."""
    return {
        "statusCode": status_code,
        "headers": {
            "content-type": "application/json",
            "X-Content-Type-Options": "nosniff",
            "X-Frame-Options": "DENY",
            "Strict-Transport-Security": "max-age=31536000; includeSubDomains",
        },
        "body": json.dumps(body),
    }
