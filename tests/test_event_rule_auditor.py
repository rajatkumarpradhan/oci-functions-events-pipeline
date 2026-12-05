import json
import unittest

from fn.audit.event_rule_auditor import (
    audit_rule,
    handle,
    validate_actions,
    validate_condition,
)

GOOD = {
    "is_enabled": True,
    "condition": {
        "eventType": ["com.oraclecloud.objectstorage.createobject"],
        "data": {"additionalDetails": {"bucketName": ["fn-image-input"]}},
    },
    "actions": [{"actionType": "FAAS", "isEnabled": True, "functionId": "ocid1.fnfunc.oc1.x.abc"}],
}


class TestCondition(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_condition(dict(GOOD["condition"])), [])

    def test_unknown_event_type(self):
        c = {"eventType": ["com.example.bogus"], "data": {"additionalDetails": {"bucketName": ["b"]}}}
        self.assertTrue(validate_condition(c))

    def test_empty_event_types(self):
        self.assertTrue(validate_condition({"eventType": [], "data": {}}))

    def test_missing_bucket_filter(self):
        c = {"eventType": ["com.oraclecloud.objectstorage.createobject"], "data": {"additionalDetails": {}}}
        self.assertTrue(validate_condition(c))

    def test_bucket_not_list(self):
        c = {"eventType": ["com.oraclecloud.objectstorage.createobject"], "data": {"additionalDetails": {"bucketName": "b"}}}
        self.assertTrue(validate_condition(c))

    def test_non_dict(self):
        self.assertTrue(validate_condition(["x"]))


class TestActions(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_actions(list(GOOD["actions"])), [])

    def test_two_actions(self):
        self.assertTrue(validate_actions([dict(GOOD["actions"][0]), dict(GOOD["actions"][0])]))

    def test_wrong_type(self):
        self.assertTrue(validate_actions([{"actionType": "ONS", "isEnabled": True}]))

    def test_disabled_action(self):
        self.assertTrue(validate_actions([{**GOOD["actions"][0], "isEnabled": False}]))

    def test_bad_function_id(self):
        self.assertTrue(validate_actions([{**GOOD["actions"][0], "functionId": "ocid1.fnapp.x"}]))

    def test_not_a_list(self):
        self.assertTrue(validate_actions({}))


class TestAuditAndHandle(unittest.TestCase):
    def test_good_rule_passes(self):
        self.assertEqual(audit_rule(dict(GOOD)), [])

    def test_disabled_rule(self):
        r = dict(GOOD)
        r["is_enabled"] = False
        self.assertTrue(audit_rule(r))

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")

    def test_handle_bad(self):
        r = json.loads(json.dumps(GOOD))
        r["actions"][0]["isEnabled"] = False
        out = handle(json.dumps(r))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{oops")["ok"])

    def test_handle_non_object(self):
        self.assertFalse(handle(json.dumps([1]))["ok"])


if __name__ == "__main__":
    unittest.main()
