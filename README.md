# oci-functions-events-pipeline

Serverless image-processing pipeline on OCI: an **Object Storage** bucket emits
create-object events, an **Events** rule routes them to an **OCI Function**
(container image), and a **Queue** collects failures for retry. Private
networking via a service gateway, container images in **OCIR**, least-privilege
IAM dynamic groups, and a Monitoring alarm on function errors. Plus a
dependency-free Python auditor that checks an Events rule JSON against
wiring guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 26 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 8 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`fn/sample_event_rule.json` is a SIMULATED, hand-written sample, clearly
labeled as such. Real deployment waits on tenancy credentials and explicit
approval; see the bottom of this README.

## Architecture

```
Object Storage bucket (input images, object events on)
        | createobject event
        v
     Events rule --------------> OCI Function (image-processor, OCIR image)
        | filter on bucket name        | success: thumbnail back to bucket
        |                              | failure: -> Queue (dead-letter)
        v                              v
   Monitoring alarm (fn errors, queue visible messages)   ONS topic -> email
```

| Module | Resources |
|---|---|
| `network` | VCN, private subnet, service gateway (all services in region) |
| `bucket` | input bucket with `object_events_enabled` |
| `registry` | OCIR container repository |
| `queue` | OCI Queue as failure dead-letter |
| `functions` | application + function (container image source, 256 MB, failure destination = queue) |
| `events` | rule: `com.oraclecloud.objectstorage.createobject` on the input bucket -> invoke function |
| `iam` | dynamic group for the function app + read/write/use policy statements |
| `monitoring` | ONS topic + CRITICAL alarm on function invocation errors |

## Python tool: Events rule auditor

`fn/audit/event_rule_auditor.py` validates a rule document: event types are
official Object Storage types, bucket-name filter present, exactly one action,
action targets the expected function, `is_enabled` on both levels. Pure
standard library, no OCI SDK.

```sh
python fn/audit/event_rule_auditor.py < fn/sample_event_rule.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Build and push the function image to the OCIR repo, note the digest.
2. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it).
3. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
