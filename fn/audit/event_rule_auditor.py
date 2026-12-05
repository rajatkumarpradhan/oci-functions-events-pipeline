"""Events rule auditor (dependency-free).

Checks an OCI Events rule document (JSON) against wiring guardrails for the
object-created -> function pipeline: official Object Storage event types,
bucket-name filter, exactly one enabled FAAS action targeting the expected
function. Runs offline; input shape:

  {"is_enabled": true,
   "condition": {"eventType": ["com.oraclecloud.objectstorage.createobject"],
                 "data": {"additionalDetails": {"bucketName": ["my-bucket"]}}},
   "actions": [{"actionType": "FAAS", "isEnabled": true,
                "functionId": "ocid1.fnfunc..."}]}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import sys

OFFICIAL_EVENT_TYPES = {
    "com.oraclecloud.objectstorage.createobject",
    "com.oraclecloud.objectstorage.deleteobject",
    "com.oraclecloud.objectstorage.updateobject",
}


def validate_condition(cond):
    """Return problems with the rule condition."""
    if not isinstance(cond, dict):
        return ["condition must be a JSON object"]
    problems = []
    types = cond.get("eventType")
    if not isinstance(types, list) or not types:
        problems.append("condition.eventType must be a non-empty list")
    else:
        for t in types:
            if t not in OFFICIAL_EVENT_TYPES:
                problems.append("unknown event type %r" % t)
    details = (cond.get("data") or {}).get("additionalDetails") or {}
    buckets = details.get("bucketName")
    if not isinstance(buckets, list) or not buckets or not all(isinstance(b, str) and b for b in buckets):
        problems.append("condition must filter on a non-empty bucketName list")
    return problems


def validate_actions(actions, expect_function=True):
    """Return problems with the action list."""
    if not isinstance(actions, list):
        return ["actions must be a list"]
    problems = []
    if len(actions) != 1:
        problems.append("expected exactly one action, got %d" % len(actions))
    for a in actions:
        if not isinstance(a, dict):
            problems.append("action must be a JSON object")
            continue
        if a.get("actionType") != "FAAS":
            problems.append("actionType must be FAAS, got %r" % a.get("actionType"))
        if a.get("isEnabled") is not True:
            problems.append("action must be enabled")
        fn = a.get("functionId")
        if expect_function and (not isinstance(fn, str) or not fn.startswith("ocid1.fnfunc")):
            problems.append("FAAS action needs a functionId starting with ocid1.fnfunc")
    return problems


def audit_rule(rule):
    """Audit a parsed rule and return a list of findings."""
    findings = []
    if rule.get("is_enabled") is not True:
        findings.append("rule must be enabled")
    findings.extend(validate_condition(rule.get("condition", {})))
    findings.extend(validate_actions(rule.get("actions", [])))
    return findings


def handle(raw):
    """Entry point: raw JSON rule -> result dict."""
    try:
        rule = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(rule, dict):
        return {"ok": False, "error": "rule must be a JSON object"}
    findings = audit_rule(rule)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
