"""Helpers for Glue jobs started by a workflow vs standalone CLI runs."""
import sys

import boto3
from awsglue.utils import getResolvedOptions


def resolve_input_key(argv, arg_name="input_key"):
    """Read input_key from --input_key (standalone) or workflow RunProperties."""
    if f"--{arg_name}" in argv:
        return getResolvedOptions(argv, [arg_name])[arg_name]

    if "--WORKFLOW_NAME" in argv and "--WORKFLOW_RUN_ID" in argv:
        wf = getResolvedOptions(argv, ["WORKFLOW_NAME", "WORKFLOW_RUN_ID"])
        client = boto3.client("glue")
        props = client.get_workflow_run_properties(
            Name=wf["WORKFLOW_NAME"],
            RunId=wf["WORKFLOW_RUN_ID"],
        )["RunProperties"]
        if arg_name in props:
            return props[arg_name]

    raise ValueError(
        f"Missing {arg_name}: pass --{arg_name} for start-job-run "
        "or set RunProperties when starting the workflow"
    )


def put_run_property(argv, key, value):
    if "--WORKFLOW_NAME" not in argv or "--WORKFLOW_RUN_ID" not in argv:
        return
    wf = getResolvedOptions(argv, ["WORKFLOW_NAME", "WORKFLOW_RUN_ID"])
    client = boto3.client("glue")
    props = client.get_workflow_run_properties(
        Name=wf["WORKFLOW_NAME"],
        RunId=wf["WORKFLOW_RUN_ID"],
    )["RunProperties"]
    props[key] = value
    client.put_workflow_run_properties(
        Name=wf["WORKFLOW_NAME"],
        RunId=wf["WORKFLOW_RUN_ID"],
        RunProperties=props,
    )
