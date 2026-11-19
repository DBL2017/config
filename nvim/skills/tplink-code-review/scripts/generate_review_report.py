#!/usr/bin/env python3
"""Render full-source findings only after validating the session record."""

import argparse
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import sys

from review_platform import atomic_write, configure_stdio, record_lock
from validate_review_record import (
    RecordError, SEVERITIES, load_record, require, text, validate, validate_record_location,
)
from discover_risk_sites import verify_sources

HAN_RE = re.compile(
    r"[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\U00020000-\U0002fa1f]"
)
LATIN_WORD_RE = re.compile(r"(?<![A-Za-z])[A-Za-z]{2,}(?![A-Za-z])")
INLINE_CODE_RE = re.compile(r"`[^`]*`")


def require_chinese_prose(value, field):
    prose = INLINE_CODE_RE.sub(" ", value)
    han_count = len(HAN_RE.findall(prose))
    latin_word_count = len(LATIN_WORD_RE.findall(prose))
    require(
        han_count >= max(2, latin_word_count + 1),
        f"{field} must use Chinese explanatory prose "
        "(at least two Han characters and more Han characters than unquoted Latin words)",
    )


def validate_report_language(record, findings, partial):
    for issue in findings:
        prefix = f"issue {issue['id']}"
        for field in ("summary", "cause", "recommendation"):
            require_chinese_prose(issue[field], f"{prefix}.{field}")
        if "rule_basis" in issue:
            for index, basis in enumerate(issue["rule_basis"]):
                require_chinese_prose(basis, f"{prefix}.rule_basis[{index}]")
        else:
            require_chinese_prose(issue["rule"], f"{prefix}.rule")

    for index, limitation in enumerate(record.get("limitations", [])):
        require_chinese_prose(limitation, f"limitations[{index}]")

    for item in record["inventory"]["files"]:
        if item["status"] == "excluded":
            require_chinese_prose(item["reason"], f"excluded file {item['path']}.reason")

    for item in record.get("prior_findings", []):
        prefix = f"prior finding {item['id']}"
        require_chinese_prose(item["summary"], f"{prefix}.summary")
        reason = item.get("reason", item.get("next_check", ""))
        require_chinese_prose(reason, f"{prefix}.reason")

    if partial:
        require_chinese_prose(record["progress"]["interruption"],
                              "progress.interruption")
        require_chinese_prose(record["progress"]["next_step"], "progress.next_step")


def render(record, issues, partial=False):
    summary = validate(record, issues, "progress" if partial else "integration")
    findings = sorted((issue for issue in issues.values() if issue["status"] == "confirmed"),
                      key=lambda issue: (SEVERITIES.index(issue["severity"]), issue["id"]))
    if partial:
        require(text(record["progress"].get("interruption")),
                "Partial report requires an observed interruption reason")
        lines = ["评审状态：未完成（阶段结果）",
                 "当前结论：" + ("需要修改" if findings else "尚不能判定"),
                 "中断原因：" + record["progress"]["interruption"]]
    else:
        lines = ["评审状态：已完成", "结论：" + ("需要修改" if findings else "通过")]
    validate_report_language(record, findings, partial)
    mapping = {}
    axes = ("Standards", "Spec") if record["source"].get("spec_available") else (None,)
    require(record["source"].get("spec_available") or
            all(issue["axis"] != "Spec" for issue in findings),
            "Spec finding without a specification source")
    for axis in axes:
        if axis:
            lines += ["", "## " + ("Standards（规范符合性）" if axis == "Standards"
                                   else "Spec（需求符合性）")]
        group = [issue for issue in findings if axis is None or issue["axis"] == axis]
        if not group:
            lines.append("未发现明确问题。" if axis else
                         ("未发现明确的功能、安全、稳定性或规范问题。" if not partial
                          else "尚无已确认问题。"))
        for issue in group:
            mapping[issue["id"]] = f"finding-{len(mapping) + 1}"
            lines += ["", f"- [{issue['severity']}] {issue['location']}：{issue['summary']}",
                      "原因：" + issue["cause"], "建议：" + issue["recommendation"]]
            if "rule_basis" in issue:
                tags = "、".join(f"`{tag}`" for tag in issue["rule_tags"]) or "无"
                lines += ["规则标签：" + tags, "规则依据："]
                lines.extend("- " + basis for basis in issue["rule_basis"])
            else:
                lines.append("规则：" + issue["rule"])
    record["report_map"] = mapping
    if not partial:
        validate(record, issues, "final")
    unresolved = [trace["id"] for trace in record["traces"]
                  if trace["status"] in ("pending", "blocked")]
    excluded = [item["path"] + ": " + item["reason"]
                for item in record["inventory"]["files"] if item["status"] == "excluded"]
    file_review = record["source"].get("review_kind", "module") == "file"
    scope = f"完整文件 {record['source']['module']}；" if file_review else ""
    file_label = "目标文件" if file_review else "实现文件"
    lines += ["", f"评审范围：{scope}发现 {record['inventory']['discovered']} 个{file_label}，"
              f"纳入 {summary['total']} 个，排除 {record['inventory']['excluded']} 个；"
              f"已逐文件初审 {summary['completed']}/{summary['total']} 个{file_label}；"
              f"规范检查闭环 {summary['standards_completed']}/{summary['standards_total']}；"
              f"跨文件追踪 {len(record['traces']) - len(unresolved)}/{len(record['traces'])}；"
              f"已登记共享状态组闭环 {summary['state_completed']}/{summary['state_total']}；"
              f"风险调用点清单 {summary['risk_inventory_completed']}/"
              f"{summary['risk_inventory_total']}；"
              f"已登记风险调用点闭环 {summary['risk_completed']}/{summary['risk_total']}；"
              + ("排除：" + "；".join(excluded) if excluded else "无排除文件。")]
    if record.get("limitations"):
        lines[-1] += " 限制：" + "；".join(record["limitations"])
    if record.get("prior_findings"):
        labels = {"pending": "待确认", "retained": "保留", "merged": "合并",
                  "withdrawn": "撤回", "excluded": "排除"}
        lines += ["", "旧发现对账："]
        for item in record["prior_findings"]:
            links = "、".join(item.get("issue_ids", []))
            reason = item.get("reason", item.get("next_check", ""))
            lines.append(f"- {item['id']} {labels[item['status']]}：{item['summary']}；"
                         f"{reason}" + (f"；关联 {links}" if links else ""))
        prior_ids = {key for item in record["prior_findings"] for key in item.get("issue_ids", [])}
        added = [f"{item['id']} {item['summary']}" for item in findings if item["id"] not in prior_ids]
        lines.append("本次新增：" + ("；".join(added) if added else "无。"))
    if partial:
        pending = (summary["remaining_files"] + summary["remaining_standards_files"]
                   + unresolved + summary["remaining_state_groups"]
                   + summary["remaining_prior_findings"]) + [
            key for key, issue in issues.items() if issue["status"] in ("pending", "blocked")]
        pending = list(dict.fromkeys(pending))
        lines.append("待续范围：" + ("、".join(pending) or "见记录中的阻塞项"))
    return "\n".join(lines) + "\n"


def report_destination(record):
    filename = record.get("report_file")
    if filename is None:
        module = Path(record["source"]["module"]).name
        if module in ("", ".", ".."):
            module = Path(record["source"]["repository"]).name
        module = re.sub(r"[^\w.-]+", "-", module).strip(".-") or "Module"
        filename = f"{datetime.now().astimezone():%Y-%m-%d}-{module}-评审报告-v1.md"
    require(isinstance(filename, str) and Path(filename).name == filename
            and re.fullmatch(r"\d{4}-\d{2}-\d{2}-[\w.-]+-评审报告-v1\.md", filename),
            "report_file must be a YYYY-MM-DD-Module-评审报告-v1.md basename")
    directory = record.get("report_directory", str(Path.cwd()))
    require(isinstance(directory, str) and Path(directory).is_absolute(),
            "report_directory must be an absolute working-directory path")
    destination = Path(directory) / filename
    destination.parent.mkdir(parents=True, exist_ok=True)
    require(not destination.parent.is_symlink(), "Report directory must not be a symlink")
    require(not destination.is_symlink(), "Report must not be a symlink")
    record["report_file"] = filename
    record["report_directory"] = str(destination.parent)
    return destination


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("record", type=Path)
    parser.add_argument("--partial", action="store_true")
    args = parser.parse_args()
    try:
        path = args.record.resolve()
        validate_record_location(path, json.loads(path.read_text(encoding="utf-8")))
        with record_lock(path.with_name("record.lock")):
            path, record, issues = load_record(path)
            if not args.partial:
                verify_sources(record)
            body = render(record, issues, args.partial)
            footer = (f"续接记录：{path}；下一项检查：{record['progress']['next_step']}\n"
                      if args.partial else f"会话记录：{path}\n")
            report = body + footer
            content_sha = hashlib.sha256(report.encode("utf-8")).hexdigest()
            prior = record.get("report", {})
            destination = report_destination(record)
            already = (destination.is_file()
                       and prior.get("content_sha") == content_sha
                       and prior.get("state") == ("partial" if args.partial else "complete")
                       and destination.read_text(encoding="utf-8") == report)
            record["report"] = {
                "content_sha": content_sha,
                "generated_at": datetime.now(timezone.utc).isoformat(),
                "state": "partial" if args.partial else "complete",
            }
            atomic_write(path, (json.dumps(record, ensure_ascii=False, indent=2) + "\n")
                         .encode("utf-8"))
            _, saved, saved_issues = load_record(path)
            validate(saved, saved_issues, "progress" if args.partial else "final")
            if not already:
                atomic_write(destination, report.encode("utf-8"))
                require(destination.read_text(encoding="utf-8") == report,
                        "Saved report read-back mismatch")
    except (OSError, ValueError, TypeError, KeyError) as error:
        print(f"Report generation refused: {error}", file=sys.stderr)
        return 1
    print(report.splitlines()[0])
    print(f"报告文件：{destination}")
    print(f"报告状态：{'unchanged' if already else 'written'}")
    return 0


if __name__ == "__main__":
    configure_stdio()
    sys.exit(main())
