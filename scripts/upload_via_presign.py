#!/usr/bin/env python3
"""
1. Call Spring Boot (or API Gateway) /api/upload/presign
2. PUT file to S3 using returned pre-signed URL
"""
import argparse
import json
import mimetypes
import sys
from pathlib import Path

try:
    import requests
except ImportError:
    print("Install: pip install requests", file=sys.stderr)
    sys.exit(1)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--api-base", default="http://localhost:8080", help="Spring Boot or API GW base URL")
    parser.add_argument("--token", default=None, help="Cognito ID token (required for API Gateway presign)")
    parser.add_argument("--file", required=True, type=Path)
    args = parser.parse_args()

    path = args.file
    if not path.is_file():
        raise SystemExit(f"File not found: {path}")

    content_type = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    presign_url = f"{args.api_base.rstrip('/')}/api/upload/presign"

    headers = {}
    if args.token:
        # API Gateway Cognito authorizer: raw JWT (no "Bearer " prefix)
        headers["Authorization"] = args.token.strip()

    resp = requests.post(
        presign_url,
        json={"filename": path.name, "contentType": content_type},
        headers=headers,
        timeout=30,
    )
    resp.raise_for_status()
    data = resp.json()
    upload_url = data["uploadUrl"]
    print(f"Uploading to key: {data.get('key')}")

    with open(path, "rb") as f:
        put = requests.put(upload_url, data=f, headers={"Content-Type": content_type}, timeout=120)
    put.raise_for_status()
    print("Upload OK:", put.status_code)


if __name__ == "__main__":
    main()
