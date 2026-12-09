import io
import json
import logging
import datetime
import re
import base64
import tempfile
import os
import oci
from fdk import response

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


def get_clients(cfg):
    """Create OCI clients - API key auth for source, Resource Principal for dest."""
    # Dest client uses Resource Principal
    signer = oci.auth.signers.get_resource_principals_signer()
    dest_client = oci.object_storage.ObjectStorageClient(config={}, signer=signer)
    dest_namespace = dest_client.get_namespace().data

    # Source client uses API key auth (for cross-tenancy cost reports access)
    api_key_b64 = cfg.get("API_PRIVATE_KEY_B64")
    api_user = cfg.get("API_USER")
    api_fingerprint = cfg.get("API_FINGERPRINT")
    api_tenancy = cfg.get("API_TENANCY")
    api_region = cfg.get("API_REGION", "ap-mumbai-1")

    if api_key_b64 and api_user and api_fingerprint and api_tenancy:
        # Write the private key to a temp file
        key_content = base64.b64decode(api_key_b64).decode("utf-8")
        key_file = tempfile.NamedTemporaryFile(mode="w", suffix=".pem", delete=False)
        key_file.write(key_content)
        key_file.close()

        source_config = {
            "user": api_user,
            "fingerprint": api_fingerprint,
            "tenancy": api_tenancy,
            "region": api_region,
            "key_file": key_file.name,
        }
        source_client = oci.object_storage.ObjectStorageClient(source_config)
    else:
        logger.warning("API key config not set, using Resource Principal for source too")
        source_client = dest_client

    return source_client, dest_client, dest_namespace


def extract_date_from_path(object_name):
    match = re.search(r'/(\d{4})/(\d{1,2})/(\d{1,2})/', object_name)
    if match:
        year, month, day = match.groups()
        return f"{year}{month.zfill(2)}{day.zfill(2)}"
    return datetime.datetime.now().strftime("%Y%m%d")


def add_date_prefix(object_name, date_prefix):
    if '/' in object_name:
        folder, filename = object_name.rsplit('/', 1)
        return f"{folder}/{date_prefix}_{filename}"
    return f"{date_prefix}_{object_name}"


def strip_date_prefix(name):
    if '/' in name:
        folder, filename = name.rsplit('/', 1)
        if "_" in filename:
            parts = filename.split("_", 1)
            if len(parts[0]) == 8 and parts[0].isdigit():
                return f"{folder}/{parts[1]}"
    else:
        if "_" in name:
            parts = name.split("_", 1)
            if len(parts[0]) == 8 and parts[0].isdigit():
                return parts[1]
    return name


def list_all_objects(client, namespace, bucket, prefix=None):
    try:
        resp = oci.pagination.list_call_get_all_results(
            client.list_objects, namespace, bucket, prefix=prefix
        )
        return resp.data.objects if resp.data and resp.data.objects else []
    except Exception as e:
        logger.error(f"Error listing objects in {bucket}: {e}")
        return []


def handler(ctx, data: io.BytesIO = None):
    cfg = ctx.Config()

    source_namespace = cfg.get("SOURCE_NAMESPACE", "bling")
    source_bucket = cfg.get("SOURCE_BUCKET")
    dest_bucket = cfg.get("DEST_BUCKET", "oci-cost-reports")
    source_prefix = cfg.get("SOURCE_PREFIX", "FOCUS Reports/")

    if not source_bucket:
        return response.Response(
            ctx,
            response_data=json.dumps({"error": "SOURCE_BUCKET config not set"}),
            headers={"Content-Type": "application/json"},
            status_code=400
        )

    try:
        source_client, dest_client, dest_namespace = get_clients(cfg)

        # Build index of already-copied files in destination
        dest_objects = list_all_objects(dest_client, dest_namespace, dest_bucket)
        existing = {strip_date_prefix(obj.name) for obj in dest_objects}
        logger.info(f"Found {len(existing)} existing files in destination")

        # List source FOCUS reports
        source_objects = list_all_objects(source_client, source_namespace, source_bucket, prefix=source_prefix)
        logger.info(f"Found {len(source_objects)} source objects")

        copied, skipped, failed, total_bytes = 0, 0, 0, 0

        for obj in source_objects:
            if obj.name in existing:
                skipped += 1
                continue

            try:
                src_data = source_client.get_object(source_namespace, source_bucket, obj.name)
                content = src_data.data.content

                date_prefix = extract_date_from_path(obj.name)
                dest_name = add_date_prefix(obj.name, date_prefix)

                dest_client.put_object(dest_namespace, dest_bucket, dest_name, content)

                copied += 1
                total_bytes += len(content)
                existing.add(obj.name)
                logger.info(f"Copied: {obj.name} -> {dest_name} ({len(content)} bytes)")
            except Exception as e:
                failed += 1
                logger.error(f"Failed to copy {obj.name}: {e}")

        summary = {
            "status": "success",
            "copied": copied,
            "skipped": skipped,
            "failed": failed,
            "total_bytes": total_bytes,
            "total_mb": round(total_bytes / 1024 / 1024, 2),
            "source_objects_found": len(source_objects)
        }
        logger.info(f"Summary: {summary}")

        return response.Response(
            ctx,
            response_data=json.dumps(summary),
            headers={"Content-Type": "application/json"}
        )

    except Exception as e:
        logger.error(f"Function error: {e}", exc_info=True)
        return response.Response(
            ctx,
            response_data=json.dumps({"error": str(e)}),
            headers={"Content-Type": "application/json"},
            status_code=500
        )
