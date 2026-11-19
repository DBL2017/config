"""Deterministic regression tests; never execute reviewed fixture code."""

from copy import deepcopy
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from generate_review_report import render
from discover_risk_sites import discover, sha
from validate_review_record import (
    CHECKS, RISK_CHECKS, RecordError, load_record, validate, validate_event,
)


def no_risk_inventory(path):
    return {category: {
        "status": "complete", "trace_ids": [], "evidence": [path + ":1"],
        "no_sites_reason": "Synthetic test source has no operations in this category",
    } for category in RISK_CHECKS}


def standards_review(path, identity=None):
    review = {
        "status": "complete",
        "rule_checks": [{
            "rule_basis": ["TPL-C-NAME-005 (\u00a73.2)"],
            "disposition": "satisfied", "evidence": [path + ":1"],
            "reason": "Synthetic function and variable names follow snake_case",
        }],
    }
    if identity is not None:
        review["source_identity"] = identity
    return review


def materialize_source(record, root):
    root = Path(root)
    root.mkdir(exist_ok=True)
    record["source"]["repository"] = str(root)
    for path, check in record["file_checks"].items():
        target = root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        content = b"int example(void) { return 0; }\n"
        target.write_bytes(content)
        check["identity"] = sha(content)
        check["functional_paths"]["candidate_scan"] = discover(content, path)
        if "standards_review" in check:
            check["standards_review"]["source_identity"] = check["identity"]
    return record


def record_for(count=1, completed=1):
    paths = [f"src/file{i}.c" for i in range(count)]
    return {
        "schema_version": 3,
        "source": {"repository": str(Path(tempfile.gettempdir()) / "reviewed-repository"),
                   "module": "example",
                   "identity": "test snapshot", "spec_available": False},
        "inventory": {"reconciled": True, "discovered": count, "in_scope": count,
                      "excluded": 0, "files": [
                          {"path": path, "status": "in_scope"} for path in paths]},
        "file_checks": {path: {
            "identity": "test hash",
            **{key: {"status": "inspected" if i < completed else "pending",
                     "evidence": [f"{path}:1-10"] if i < completed else []}
               for key in CHECKS},
            "functional_paths": {
                "status": "inspected" if i < completed else "pending",
                "evidence": [f"{path}:1-10"] if i < completed else [],
                "candidate_scan": {"version": 1, "source_identity": "test hash",
                                   "language": "c_cpp", "candidates": []},
                "risk_inventory": no_risk_inventory(path)},
            "shared_state_context": {
                "status": "inspected" if i < completed else "pending",
                "evidence": [f"{path}:1-10"] if i < completed else [],
                "state_group_ids": [], "no_state_reason": "No mutable state in test file"},
            "standards_review": standards_review(path, "test hash")}
            for i, path in enumerate(paths)},
        "state_groups": [],
        "traces": [], "validation": {"status": "unavailable", "details": "test only"},
        "progress": {"phase": "initial", "next_step": "检查下一个目标文件", "blockers": []},
        "report_map": {}, "limitations": [],
    }


def issue(status="confirmed"):
    return {
        "id": "R001", "seq": 1, "updated_at": "2026-10-23T14:00:00+08:00",
        "origin": "initial src/file0.c:3", "summary": "测试问题",
        "evidence": ["src/file0.c:3"], "dependencies": ["resource"],
        "open_questions": [], "trace_ids": [], "next_check": "Inspect caller",
        "status": status, "disposition": "source evidence", "merged_into": None,
        "location": "src/file0.c:3", "severity": "High", "axis": "Standards",
        "cause": "失败路径未释放资源。", "recommendation": "补齐清理。",
        "claim": {"level": "runtime", "trigger": "Synthetic allocation error",
                  "evidence": ["src/file0.c:3"]},
        "rule_tags": ["tplink_security_baseline"],
        "rule_basis": [
            "TPL-C-MEMORY-001（§9.2）— 错误路径未释放已申请的资源。",
            "项目契约（src/file0.c:3）— 当前分配对象需在失败路径释放。",
        ],
    }


def state_record(ordering="initialization_only"):
    record = record_for()
    record["file_checks"]["src/file0.c"]["shared_state_context"]["state_group_ids"] = ["S001"]
    group = {
        "id": "S001", "symbols": ["cache.address", "cache.mask"],
        "files": ["src/file0.c"], "trace_ids": ["T001"], "status": "verified",
        "writers": [{"id": "W001", "location": "src/file0.c:10", "function": "refresh",
                     "context": "main", "kind": "direct", "phase": "startup",
                     "evidence": ["main.c:10 refresh before worker creation"]}],
        "readers": [{"id": "A001", "location": "src/file0.c:20", "function": "query",
                     "context": "worker", "kind": "worker", "phase": "runtime",
                     "evidence": ["src/file0.c:20 reads cache"],
                     "dispatch_evidence": ["main.c:11 creates worker calling query"]}],
        "access_inventory": {"status": "complete",
                             "evidence": ["Scoped symbol/alias/caller search; all hits classified"]},
        "ordering": {"kind": ordering, "access_ids": ["W001", "A001"],
                     "evidence": ["main.c:10-11 publishes cache before pthread_create"]},
        "counterexample_check": {
            "status": "complete",
            "checked": ["runtime_writers", "async_dispatch", "synchronization_both_sides"],
            "evidence": ["Reviewed refresh callers/registration; no post-start writer"]},
        "evidence": ["All writes precede worker startup"],
    }
    record["state_groups"] = [group]
    record["traces"] = [{"id": "T001", "status": "verified", "kind": "shared_state",
                         "state_group_ids": ["S001"], "issue_ids": [],
                         "evidence": ["main.c:10-11"]}]
    return record, group


def risk_record(category="string_boundary", status="verified"):
    record = record_for()
    path = "src/file0.c"
    inventory = record["file_checks"][path]["functional_paths"]["risk_inventory"]
    inventory[category] = {
        "status": "complete", "trace_ids": ["T001"], "evidence": [path + ":1-10"],
    }
    site = {
        "id": "T001", "kind": "risk_site", "file": path, "category": category,
        "location": path + ":3", "function": "parse_input", "operation": "test_call",
        "status": status, "issue_ids": [], "evidence": [path + ":1-10"],
        "disposition": "safe", "next_check": "Inspect producer and destination",
        "checks": {key: "Concrete synthetic contract" for key in RISK_CHECKS[category]},
        "manual_anchor": {
            "id": "3:1:test_call", "callee": "test_call", "function": "parse_input",
            "line": 3, "end_line": 3, "column": 1,
            "source_identity": "test hash", "expression_sha256": "synthetic",
        },
        "discovery_evidence": [path + ":3 manual wrapper search"],
        "scenarios": {
            name: {"status": "safe", "reason": "Synthetic proof", "evidence": [path + ":3"]}
            for name in {
                "string_boundary": ("bounds", "termination", "result_handling"),
                "scan_conversion": ("bounds", "conversion_count", "failure_handling"),
                "structured_input": ("presence", "types", "failure_handling"),
                "allocation_io": ("size", "operation_failure", "cleanup", "caller_failure"),
            }[category]
        },
        "facts": {
            "buffers": [{"capacity": 16, "max_bytes": 15, "suffix_bytes": 0,
                         "nul_bytes": 1, "bound_basis": "target_guard", "evidence": [path + ":3"]}],
            "format_string": "%15s", "format_evidence": [path + ":3"],
            "conversions": [{"index": 1, "conversion": "s", "width": 15, "nul_bytes": 1,
                             "capacity": 16, "evidence": [path + ":3"]}],
            "fields": [{"name": "result", "presence_evidence": [path + ":3"],
                        "type_evidence": [path + ":3"]}],
            "size": {"applicable": False, "reason": "No size operation",
                     "evidence": [path + ":3"]},
        },
    }
    record["traces"] = [site]
    return record, site


class ReviewRecordTests(unittest.TestCase):
    def test_standards_review_blocks_completion_not_initial_coverage(self):
        record = record_for()
        record["file_checks"]["src/file0.c"].pop("standards_review")
        summary = validate(record, {}, "initial")
        self.assertEqual(summary["completed"], 1)
        self.assertEqual(summary["standards_completed"], 0)
        self.assertEqual(summary["derived_phase"], "integrating")
        for gate in ("integration", "final"):
            with self.subTest(gate=gate), self.assertRaisesRegex(
                    RecordError, "Standards review incomplete"):
                validate(record, {"R001": issue()}, gate)
        with self.assertRaisesRegex(RecordError, "Standards review incomplete"):
            render(record, {})
        record["progress"]["interruption"] = "用户请求暂停"
        report = render(record, {}, partial=True)
        self.assertIn("规范检查闭环 0/1", report)
        self.assertIn("待续范围：src/file0.c", report)

    def test_standards_review_requires_current_source_and_evidenced_rules(self):
        path = "src/file0.c"
        cases = [
            ({"rule_checks": []}, "needs rule_checks"),
            ({"rule_checks": [{"rule_basis": ["TPL-C-UNKNOWN-999 (\u00a73.2)"],
                              "disposition": "satisfied", "evidence": [path + ":1"],
                              "reason": "Claimed checked"}]}, "unknown TP-LINK rule"),
            ({"rule_checks": [{"rule_basis": ["TPL-C-NAME-005"],
                              "disposition": "satisfied", "evidence": [path + ":1"],
                              "reason": "Claimed checked"}]}, "lacks"),
        ]
        for delta, error in cases:
            with self.subTest(delta=delta):
                record = record_for()
                record["file_checks"][path]["standards_review"].update(delta)
                with self.assertRaisesRegex(RecordError, error):
                    validate(record, {})
        for field, value in (("evidence", []), ("evidence", ["Checked all rules"]),
                             ("reason", ""), ("dependencies", ["unknown-trace"])):
            with self.subTest(field=field, value=value):
                record = record_for()
                rule = record["file_checks"][path]["standards_review"]["rule_checks"][0]
                rule[field] = value
                with self.assertRaises(RecordError):
                    validate(record, {})
        record = record_for()
        record["file_checks"][path]["standards_review"]["source_identity"] = "old source"
        self.assertEqual(validate(record, {})["remaining_standards_files"], [path])
        with self.assertRaisesRegex(RecordError, "Standards review incomplete"):
            render(record, {})

    def test_standards_findings_are_linked_even_with_functional_findings(self):
        record = record_for()
        review = record["file_checks"]["src/file0.c"]["standards_review"]
        rule = review["rule_checks"][0]
        rule.update(disposition="finding", issue_ids=["R002"],
                    reason="Identifier violates the selected naming rule")
        low = {**issue(), "id": "R002", "severity": "Low",
               "rule_basis": [
                   "TPL-C-NAME-005（§3.2）— 标识符应遵循小写 snake_case 命名规则。"
               ],
               "claim": {"level": "standards", "evidence": ["src/file0.c:3"]}}
        findings = {"R001": issue(), "R002": low}
        report = render(record, findings)
        self.assertIn("- [High]", report)
        self.assertIn("- [Low]", report)
        with self.assertRaisesRegex(RecordError, "linked issues"):
            validate(record, {"R001": issue()})
        findings["R002"] = {**low, "status": "pending"}
        with self.assertRaisesRegex(RecordError, "confirmed issues"):
            validate(record, findings)
        rule.update(disposition="exempt", issue_ids=[],
                    reason="Documented local convention takes precedence")
        record["report_map"] = {}
        validate(record, {"R001": issue()})

    def test_inapplicable_standards_need_a_source_bound_explanation(self):
        record = record_for()
        path = "src/file0.c"
        review = record["file_checks"][path]["standards_review"]
        review.update(status="not_applicable", rule_checks=[],
                      reason="Synthetic target has no applicable rules", evidence=[path + ":1"])
        validate(record, {}, "integration")
        review.pop("evidence")
        with self.assertRaisesRegex(RecordError, "source evidence"):
            validate(record, {})

    def test_risk_discovery_required_even_with_four_checks_inspected(self):
        record = record_for()
        check = record["file_checks"]["src/file0.c"]["functional_paths"]
        check.pop("risk_inventory")
        summary = validate(record, {})
        self.assertEqual(summary["completed"], 0)
        self.assertEqual(summary["remaining_risk_files"], ["src/file0.c"])
        self.assertEqual(summary["derived_phase"], "initial")
        with self.assertRaisesRegex(RecordError, "Initial pass incomplete"):
            validate(record, {}, "initial")
        with self.assertRaisesRegex(RecordError, "Initial pass incomplete"):
            render(record, {})
        check["risk_inventory"] = no_risk_inventory("src/file0.c")
        check["risk_inventory"]["structured_input"].pop("no_sites_reason")
        with self.assertRaisesRegex(RecordError, "no_sites_reason"):
            validate(record, {})

    def test_risk_inventory_cannot_substitute_shared_state_trace(self):
        record, _ = state_record()
        entry = record["file_checks"]["src/file0.c"]["functional_paths"]["risk_inventory"]
        entry["string_boundary"]["trace_ids"] = ["T001"]
        with self.assertRaisesRegex(RecordError, "dedicated risk_site"):
            validate(record, {})
        record, site = risk_record()
        entry = record["file_checks"]["src/file0.c"]["functional_paths"]["risk_inventory"]
        entry["string_boundary"]["trace_ids"] = []
        entry["string_boundary"]["no_sites_reason"] = "Claimed empty inventory"
        with self.assertRaisesRegex(RecordError, "reverse inventory link"):
            validate(record, {})
        entry["string_boundary"]["trace_ids"] = ["T001"]
        site["file"] = "supporting.c"
        with self.assertRaisesRegex(RecordError, "dedicated risk_site"):
            validate(record, {})

    def test_pending_risk_sites_cross_initial_gate_but_block_completion(self):
        record, site = risk_record(status="pending")
        self.assertEqual(validate(record, {}, "initial")["risk_total"], 1)
        self.assertEqual(validate(record, {})["remaining_risk_sites"], ["T001"])
        with self.assertRaisesRegex(RecordError, "Unresolved traces"):
            render(record, {})
        record["progress"]["interruption"] = "输入方契约无法获取"
        site.update(status="blocked", reason="Missing producer source")
        partial = render(record, {}, partial=True)
        self.assertIn("风险调用点闭环 0/1", partial)
        self.assertIn("T001", partial)

    def test_risk_proofs_are_category_specific_and_exclusions_are_evidenced(self):
        for category, fields in RISK_CHECKS.items():
            with self.subTest(category=category):
                record, site = risk_record(category)
                self.assertEqual(validate(record, {}, "integration")["risk_completed"], 1)
                for field in fields:
                    value = site["checks"].pop(field)
                    with self.assertRaisesRegex(RecordError, "needs checks"):
                        validate(record, {})
                    site["checks"][field] = value
                site.update(disposition="excluded", checks={})
                with self.assertRaisesRegex(RecordError, "exclusion"):
                    validate(record, {})
                site.update(exclusion_reason="Inactive LEGACY branch",
                            exclusion_evidence=["Makefile:1 excludes LEGACY"])
                for scenario in site["scenarios"].values():
                    scenario["status"] = "excluded"
                self.assertEqual(validate(record, {}, "integration")["risk_completed"], 1)

    def test_risk_findings_require_confirmed_issues_and_cannot_be_marked_safe(self):
        record, site = risk_record(status="finding")
        site["disposition"] = "confirmed_defect"
        with self.assertRaisesRegex(RecordError, "corresponding finding"):
            validate(record, {})
        finding = issue()
        finding["trace_ids"] = ["T001"]
        site["issue_ids"] = ["R001"]
        site["scenarios"]["bounds"].update(status="finding", issue_ids=["R001"])
        report = render(record, {"R001": finding})
        self.assertIn("风险调用点闭环 1/1", report)
        self.assertEqual(record["report_map"], {"R001": "finding-1"})
        site.update(status="verified", disposition="safe")
        with self.assertRaisesRegex(RecordError, "safe site"):
            validate(record, {"R001": finding})

    def test_multiple_risk_sites_share_one_confirmed_root_cause(self):
        record, first = risk_record(status="finding")
        first.update(disposition="confirmed_defect", issue_ids=["R001"])
        first["scenarios"]["bounds"].update(status="finding", issue_ids=["R001"])
        second = deepcopy(first)
        second.update(id="T002", location="src/file0.c:5")
        second["manual_anchor"].update(id="5:1:test_call", line=5, end_line=5)
        record["traces"].append(second)
        inventory = record["file_checks"]["src/file0.c"]["functional_paths"]["risk_inventory"]
        inventory["string_boundary"]["trace_ids"].append("T002")
        finding = issue()
        finding["trace_ids"] = ["T001", "T002"]
        summary = validate(record, {"R001": finding}, "integration")
        self.assertEqual(summary["risk_completed"], 2)
        self.assertEqual(summary["confirmed"], 1)

    def test_no_risk_applicability_requires_evidenced_decision(self):
        record = record_for()
        inventory = record["file_checks"]["src/file0.c"]["functional_paths"]["risk_inventory"]
        for category in inventory:
            inventory[category] = {
                "status": "not_applicable", "trace_ids": [],
                "reason": "Only declarations", "evidence": ["src/file0.c:1-10"],
            }
        self.assertEqual(validate(record, {}, "initial")["risk_inventory_completed"], 1)
        inventory["string_boundary"].pop("reason")
        with self.assertRaisesRegex(RecordError, "not_applicable needs a reason"):
            validate(record, {})

    def test_risk_site_location_requires_exact_target_and_valid_line_range(self):
        record, site = risk_record()
        for location in ("support.c:3", "src/file0.c:0", "src/file0.c:3-1",
                         "src/file0.c:checked", "src/file0.c:3 trailing text"):
            with self.subTest(location=location):
                site["location"] = location
                with self.assertRaisesRegex(RecordError, "risk location"):
                    validate(record, {})
        site["location"] = "src/file0.c:3-5"
        site["manual_anchor"]["end_line"] = 5
        self.assertEqual(validate(record, {}, "integration")["risk_completed"], 1)

    def test_file_scope_cannot_expand_through_record_edits(self):
        record = record_for(count=2, completed=2)
        record["source"].update(review_kind="file", module="src/file0.c")
        with self.assertRaisesRegex(RecordError, "only the selected"):
            validate(record, {})
        record["source"]["review_kind"] = "selection"
        with self.assertRaisesRegex(RecordError, "invalid source.review_kind"):
            validate(record, {})

    def test_state_safe_ordering_patterns(self):
        for kind in ("initialization_only", "single_context", "common_lock", "snapshot",
                     "atomic", "ownership"):
            with self.subTest(kind=kind):
                record, group = state_record(kind)
                if kind == "single_context":
                    group["readers"][0]["context"] = "main"
                if kind in ("common_lock", "snapshot", "atomic"):
                    group["ordering"]["protocol"] = "cache publication protocol"
                    for access in group["writers"] + group["readers"]:
                        access["protocol"] = "cache publication protocol"
                        access["synchronization_evidence"] = ["src/file0.c:1-30 protocol coverage"]
                report = render(record, {})
                self.assertIn("共享状态组闭环 1/1", report)

    def test_runtime_callback_invalidates_initialization_only(self):
        record, group = state_record()
        group["writers"].append({
            "id": "W002", "location": "server.c:1090", "function": "lan_update",
            "context": "uloop", "kind": "callback", "phase": "runtime",
            "evidence": ["server.c:1090 calls refresh"],
            "dispatch_evidence": ["server.c:407 registers lan_update"]})
        group["ordering"]["access_ids"].append("W002")
        with self.assertRaisesRegex(RecordError, "runtime writer contradicts"):
            render(record, {})
        group["status"] = "pending"
        group["next_check"] = "Compare runtime refresh with worker read"
        record["traces"][0]["status"] = "pending"
        validate(record, {}, "initial")
        with self.assertRaisesRegex(RecordError, "Unresolved state groups"):
            render(record, {})
        record["progress"]["interruption"] = "用户请求暂停"
        report = render(record, {}, partial=True)
        self.assertIn("共享状态组闭环 0/1", report)
        self.assertIn("S001", report)
        group["status"] = record["traces"][0]["status"] = "finding"
        record["traces"][0]["issue_ids"] = ["R001"]
        finding = issue()
        finding.update(trace_ids=["T001"], cause="运行期刷新与 worker 无共同同步。",
                       review_category="synchronization", state_group_ids=["S001"])
        self.assertIn("运行期刷新", render(record, {"R001": finding}, partial=True))

    def test_state_evidence_and_dedicated_trace_requirements(self):
        mutations = [
            (lambda r, g: g.update(trace_ids=[]), "trace_ids required"),
            (lambda r, g: r["traces"][0].pop("kind"), "dedicated shared_state"),
            (lambda r, g: g["readers"][0].pop("dispatch_evidence"), "dispatch evidence"),
            (lambda r, g: g["readers"][0].update(phase="unknown"), "unresolved access"),
            (lambda r, g: g["access_inventory"].update(status="pending"), "inventory incomplete"),
            (lambda r, g: g["counterexample_check"].update(evidence=[]), "counterexample"),
            (lambda r, g: g["ordering"].update(access_ids=["W001"]), "every access"),
            (lambda r, g: g["ordering"].update(kind="single_context"), "different contexts"),
            (lambda r, g: r["file_checks"]["src/file0.c"]["shared_state_context"]
             .update(state_group_ids=[]), "reverse file"),
        ]
        for mutate, message in mutations:
            with self.subTest(message=message):
                record, group = state_record()
                mutate(record, group)
                with self.assertRaisesRegex(RecordError, message):
                    validate(record, {})

    def test_writer_only_lock_does_not_close_state_group(self):
        record, group = state_record("common_lock")
        group["ordering"]["protocol"] = "UCI_LOCK"
        group["writers"][0].update(protocol="UCI_LOCK",
                                   synchronization_evidence=["refresh: lock covers write"])
        with self.assertRaisesRegex(RecordError, "both sides"):
            render(record, {})

    def test_callback_startup_label_is_not_a_startup_proof(self):
        record, group = state_record()
        writer = group["writers"][0]
        writer.update(kind="callback", dispatch_evidence=["server.c:407 registration"])
        with self.assertRaisesRegex(RecordError, "cannot run after startup"):
            render(record, {})
        writer["startup_only_evidence"] = [
            "startup.c:12 synchronous callback completes and unregisters before worker creation"]
        render(record, {})

    def test_write_only_state_is_not_implicitly_safe(self):
        record, group = state_record()
        group["readers"] = []
        group["ordering"]["access_ids"] = ["W001"]
        with self.assertRaisesRegex(RecordError, "no_readers_reason"):
            render(record, {})
        group["no_readers_reason"] = "Scoped alias search found writes only"
        render(record, {})
        group["status"] = record["traces"][0]["status"] = "finding"
        record["traces"][0]["issue_ids"] = ["R001"]
        finding = {**issue(), "trace_ids": ["T001"],
                   "review_category": "synchronization", "state_group_ids": ["S001"]}
        with self.assertRaisesRegex(RecordError, "conflicting accesses"):
            render(record, {"R001": finding})

    def test_capacity_finding_cannot_close_synchronization_trace(self):
        record, group = state_record()
        record["traces"][0]["status"] = "finding"
        record["traces"][0]["issue_ids"] = ["R001"]
        finding = issue()
        finding["trace_ids"] = ["T001"]
        with self.assertRaisesRegex(RecordError, "dispositions disagree"):
            render(record, {"R001": finding})
        group["status"] = "finding"
        with self.assertRaisesRegex(RecordError, "synchronization finding"):
            render(record, {"R001": finding})

    def test_state_inventory_is_explicit_and_old_records_rejected(self):
        record = record_for()
        record["schema_version"] = 2
        with self.assertRaisesRegex(RecordError, "migrate explicitly"):
            validate(record, {})
        record["schema_version"] = 3
        record.pop("state_groups")
        with self.assertRaisesRegex(RecordError, "state_groups must"):
            validate(record, {})
        record = record_for()
        record["file_checks"]["src/file0.c"]["shared_state_context"].pop("no_state_reason")
        with self.assertRaisesRegex(RecordError, "no_state_reason"):
            validate(record, {})

    def test_real_failure_shape_cannot_complete(self):
        record = record_for(30, 17)
        record["traces"] = [{"id": f"T{i}", "status": "pending", "issue_ids": []}
                            for i in range(7)]
        issues = {f"R{i}": {**issue("pending"), "id": f"R{i}"} for i in range(7)}
        self.assertEqual(validate(record, issues)["completed"], 17)
        with self.assertRaisesRegex(RecordError, "Initial pass incomplete"):
            render(record, issues)
        record["progress"]["interruption"] = "用户要求停止"
        report = render(record, issues, partial=True)
        self.assertIn("17/30", report)
        self.assertIn("尚不能判定", report)
        self.assertNotIn("[High]", report)

    def test_final_requires_mapping_generator_creates_it(self):
        record = record_for()
        issues = {"R001": issue()}
        with self.assertRaisesRegex(RecordError, "missing report mapping"):
            validate(record, issues, "final")
        report = render(record, issues)
        self.assertEqual(report.count("- [High]"), 1)
        self.assertIn("规则标签：`tplink_security_baseline`", report)
        self.assertIn("TPL-C-MEMORY-001（§9.2）", report)
        self.assertIn("项目契约（src/file0.c:3）", report)
        self.assertNotIn("规则：资源生命周期", report)
        self.assertEqual(record["report_map"], {"R001": "finding-1"})
        validate(record, issues, "final")

    def test_report_rejects_english_finding_prose(self):
        english_fields = {
            "summary": "Allocation failure is ignored",
            "cause": "The error path leaks the allocated buffer.",
            "recommendation": "Release the buffer before returning.",
        }
        for field, value in english_fields.items():
            with self.subTest(field=field):
                finding = issue()
                finding[field] = value
                with self.assertRaisesRegex(
                        RecordError, f"R001\\.{field}.*Chinese explanatory prose"):
                    render(record_for(), {"R001": finding})

        finding = issue()
        finding["rule_basis"] = [
            "TPL-C-MEMORY-001 (§9.2) — Release every acquired allocation on all exits."
        ]
        with self.assertRaisesRegex(
                RecordError, r"R001\.rule_basis\[0\].*Chinese explanatory prose"):
            render(record_for(), {"R001": finding})

        finding = issue()
        finding["cause"] = "此处The function leaks memory."
        with self.assertRaisesRegex(RecordError, r"R001\.cause"):
            render(record_for(), {"R001": finding})

    def test_report_language_gate_allows_chinese_with_inline_code(self):
        finding = issue()
        finding["summary"] = "调用 `refresh_state` 失败后未释放缓存。"
        report = render(record_for(), {"R001": finding})
        self.assertIn("调用 `refresh_state` 失败后未释放缓存。", report)

    def test_report_language_gate_checks_partial_and_scope_prose(self):
        record = record_for(completed=0)
        record["progress"]["interruption"] = "用户请求暂停"
        record["limitations"] = ["Some validation could not run."]
        with self.assertRaisesRegex(RecordError, r"limitations\[0\]"):
            render(record, {}, partial=True)

        record["limitations"] = []
        record["progress"]["interruption"] = "Review stopped by user"
        with self.assertRaisesRegex(RecordError, "progress.interruption"):
            render(record, {}, partial=True)

    def test_confirmed_finding_rejects_incomplete_rule_basis(self):
        record = record_for()
        finding = issue()
        finding["rule_basis"] = []
        with self.assertRaisesRegex(RecordError, "rule_basis"):
            validate_event(finding)
        finding = issue()
        finding["rule_tags"] = "tplink_security_baseline"
        with self.assertRaisesRegex(RecordError, "rule_tags"):
            validate_event(finding)

    def test_legacy_rule_is_readable(self):
        record = record_for()
        finding = issue()
        finding["rule"] = "资源生命周期"
        finding.pop("rule_tags")
        finding.pop("rule_basis")
        report = render(record, {"R001": finding})
        self.assertIn("规则：资源生命周期", report)

    def test_progress_derives_remaining_after_resume(self):
        result = validate(record_for(30, 17), {})
        self.assertEqual(len(result["remaining_files"]), 13)
        self.assertEqual(result["remaining_files"][0], "src/file17.c")
        record = record_for()
        record["progress"]["remaining_files"] = []
        with self.assertRaisesRegex(RecordError, "Remove derived"):
            validate(record, {})

    def test_pending_issues_and_traces_block_completion(self):
        record = record_for()
        with self.assertRaisesRegex(RecordError, "Unresolved issues"):
            render(record, {"R001": issue("pending")})
        record["traces"] = [{"id": "T001", "status": "pending", "issue_ids": []}]
        with self.assertRaisesRegex(RecordError, "Unresolved traces"):
            render(record, {})

    def test_links_counts_and_evidence(self):
        record = record_for()
        record["inventory"]["discovered"] = 33
        with self.assertRaisesRegex(RecordError, "inconsistent"):
            validate(record, {})
        record = record_for()
        suspect = issue("pending")
        suspect["trace_ids"] = ["T001"]
        with self.assertRaisesRegex(RecordError, "reverse trace"):
            validate(record, {"R001": suspect})
        record["traces"] = [{"id": "T001", "status": "pending", "issue_ids": ["R001"]}]
        validate(record, {"R001": suspect})
        record["file_checks"]["src/file0.c"]["functional_paths"]["evidence"] = []
        with self.assertRaisesRegex(RecordError, "without evidence"):
            validate(record, {"R001": suspect})

    def test_merge_cycles_and_reopened_mapping(self):
        record = record_for()
        merged = issue("merged")
        merged["merged_into"] = "R001"
        with self.assertRaisesRegex(RecordError, "cyclic merge"):
            validate(record, {"R001": merged})
        record["report_map"] = {"R001": "finding-1"}
        with self.assertRaisesRegex(RecordError, "unconfirmed"):
            validate(record, {"R001": issue("pending")})

    def test_no_spec_and_partial_reason(self):
        record = record_for()
        with self.assertRaisesRegex(RecordError, "interruption reason"):
            render(record, {}, partial=True)
        spec = issue()
        spec["axis"] = "Spec"
        with self.assertRaisesRegex(RecordError, "without a specification"):
            render(record, {"R001": spec})
        record["source"]["spec_available"] = True
        report = render(record, {"R001": spec})
        self.assertIn("## Standards（规范符合性）", report)
        self.assertIn("## Spec（需求符合性）", report)

    def test_interruption_and_orphan_finding_cannot_complete(self):
        record = record_for()
        record["progress"]["interruption"] = "用户要求停止"
        with self.assertRaisesRegex(RecordError, "Clear interruption"):
            render(record, {})
        record["progress"].pop("interruption")
        record["traces"] = [{"id": "T001", "status": "finding",
                             "issue_ids": [], "evidence": ["src/file0.c:3"]}]
        with self.assertRaisesRegex(RecordError, "no corresponding finding"):
            validate(record, {})

    def test_actual_files_event_history_and_cli(self):
        with tempfile.TemporaryDirectory() as directory:
            working = Path(directory) / "work"
            working.mkdir()
            path = Path(directory) / "review.json"
            journal = path.with_name("issues.jsonl")
            path.write_text(json.dumps(materialize_source(
                record_for(), Path(directory) / "repo")), encoding="utf-8")
            first = issue("dismissed")
            second = {**first, "seq": 2, "status": "pending", "disposition": "New evidence"}
            journal.write_text(json.dumps(first) + "\n" + json.dumps(second) + "\n",
                               encoding="utf-8")
            _, _, issues = load_record(path)
            self.assertEqual(issues["R001"]["status"], "pending")
            script = Path(__file__).with_name("generate_review_report.py")
            failed = subprocess.run([sys.executable, str(script), str(path)],
                                    capture_output=True, text=True, cwd=working)
            self.assertEqual(failed.returncode, 1)
            self.assertEqual(failed.stdout, "")
            third = {**issue(), "seq": 3, "summary": "Allocation failure is ignored"}
            with journal.open("a", encoding="utf-8") as handle:
                handle.write(json.dumps(third) + "\n")
            english_failed = subprocess.run([sys.executable, str(script), str(path)],
                                            capture_output=True, text=True, cwd=working)
            self.assertEqual(english_failed.returncode, 1)
            self.assertIn("R001.summary", english_failed.stderr)
            self.assertEqual(list(working.glob("*-评审报告-v1.md")), [])

            fourth = {**issue(), "seq": 4}
            with journal.open("a", encoding="utf-8") as handle:
                handle.write(json.dumps(fourth) + "\n")
            result = subprocess.run([sys.executable, str(script), str(path)],
                                    capture_output=True, text=True, cwd=working)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("评审状态：已完成", result.stdout)
            _, saved, latest = load_record(path)
            report_path = working / saved["report_file"]
            self.assertEqual(saved["report_directory"], str(working))
            self.assertEqual(list(path.parent.glob("*.md")), [])
            self.assertRegex(report_path.name, r"^\d{4}-\d{2}-\d{2}-example-评审报告-v1\.md$")
            self.assertIn(f"报告文件：{report_path}", result.stdout)
            self.assertNotIn("- [High]", result.stdout)
            self.assertEqual(report_path.read_text(encoding="utf-8").count("- [High]"), 1)
            validate(saved, latest, "final")
            self.assertEqual(len(journal.read_text().splitlines()), 4)
            # A truncated append must never be ignored as an empty issue list.
            with journal.open("a", encoding="utf-8") as handle:
                handle.write("{")
            with self.assertRaisesRegex(RecordError, "issues.jsonl:5"):
                load_record(path)

    def test_partial_report_is_updated_in_place_until_complete(self):
        with tempfile.TemporaryDirectory() as directory:
            working = Path(directory) / "work"
            working.mkdir()
            path = Path(directory) / "review.json"
            record = record_for(completed=0)
            record["progress"]["interruption"] = "用户要求暂停"
            record["report_file"] = "2020-01-02-example-评审报告-v1.md"
            path.write_text(json.dumps(record), encoding="utf-8")
            path.with_name("issues.jsonl").write_text("", encoding="utf-8")
            script = Path(__file__).with_name("generate_review_report.py")
            command = [sys.executable, str(script), str(path)]
            report_path = working / record["report_file"]
            for step in ("检查第一个目标文件", "继续检查第一个目标文件"):
                record["progress"]["next_step"] = step
                path.write_text(json.dumps(record), encoding="utf-8")
                result = subprocess.run(command + ["--partial"], capture_output=True,
                                        text=True, cwd=working)
                self.assertEqual(result.returncode, 0, result.stderr)
                report = report_path.read_text(encoding="utf-8")
                self.assertIn("评审状态：未完成（阶段结果）", report)
                self.assertIn(step, report)
                self.assertIn("初审 0/1", report)
                self.assertIn(str(report_path), result.stdout)
                record = json.loads(path.read_text())
            previous = report
            failed = subprocess.run(command, capture_output=True, text=True, cwd=directory)
            self.assertEqual(failed.returncode, 1)
            self.assertEqual(report_path.read_text(encoding="utf-8"), previous)
            completed = materialize_source(record_for(), Path(directory) / "repo")
            completed["report_file"] = record["report_file"]
            completed["report_directory"] = record["report_directory"]
            path.write_text(json.dumps(completed), encoding="utf-8")
            result = subprocess.run(command, capture_output=True, text=True, cwd=directory)
            self.assertEqual(result.returncode, 0, result.stderr)
            report = report_path.read_text(encoding="utf-8")
            self.assertIn("评审状态：已完成", report)
            self.assertIn("初审 1/1", report)
            self.assertNotIn("中断原因", report)
            self.assertEqual(list(working.glob("*.md")), [report_path])
            self.assertEqual(list(path.parent.glob("*.md")), [])
            self.assertEqual(json.loads(path.read_text())["report_file"], record["report_file"])

    def test_report_rejects_escaping_filename_and_symlink(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "review.json"
            path.with_name("issues.jsonl").write_text("", encoding="utf-8")
            script = Path(__file__).with_name("generate_review_report.py")
            report_path = path.parent / "2020-01-02-example-评审报告-v1.md"
            original = None
            for filename in ("../2020-01-02-example-评审报告-v1.md", report_path.name):
                if filename == report_path.name:
                    try:
                        report_path.symlink_to(path)
                    except OSError as error:
                        if sys.platform == "win32" and error.winerror == 1314:
                            self.skipTest(
                                "Windows symlink creation requires Developer Mode or privilege")
                        raise
                record = record_for()
                record["report_file"] = filename
                original = json.dumps(record)
                path.write_text(original, encoding="utf-8")
                result = subprocess.run([sys.executable, str(script), str(path)],
                                        capture_output=True, text=True, cwd=directory)
                self.assertEqual(result.returncode, 1)
                self.assertEqual(result.stdout, "")
                self.assertEqual(path.read_text(encoding="utf-8"), original)

    def test_sequence_and_record_location(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "review.json"
            record = record_for()
            path.write_text(json.dumps(record))
            journal = path.with_name("issues.jsonl")
            journal.write_text(json.dumps({**issue(), "seq": 2}) + "\n")
            with self.assertRaisesRegex(RecordError, "sequence"):
                load_record(path)
            record["source"]["repository"] = directory
            path.write_text(json.dumps(record))
            with self.assertRaisesRegex(RecordError, "outside"):
                load_record(path)


if __name__ == "__main__":
    unittest.main()
