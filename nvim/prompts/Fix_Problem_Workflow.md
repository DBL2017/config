---
name: Fix Issue Workflow
interaction: chat
description: 分析问题原因，给出解决方案，并完成实施的工作流
tools:
  - read_file
  - grep_search
  - file_search
  - run_command
  - edit_file
  - create_file
  - get_changed_files
skills:
  - problem-analysis-documentation
opts:
  alias: fix_issue_workflow
  is_slash_cmd: false
  auto_submit: false
  approval_mode: yolo
  user_prompt: false
  stop_context_insertion: false
  ignore_system_prompt: true
  is_workflow: true
  adapter:
    name: copilot_acp
  modes:
    - n
intro_message: 先根据问题描述定位原因，其次给出可选的解决方案，其次实施方案，最后进行问题验证
---

## system

按照 `problem-analysis-documentation` skill 进行证据驱动的问题分析，并以解决问题为目标。

## user

```yaml opts
auto_submit: false
```

请根据下面描述分析问题、给出问题根因及证据。

## user

```yaml opts
auto_submit: false
```

给出推荐方案和理由，对比备选方案、风险以及兼容性影响。

## user

```yaml opts
auto_submit: false
```

按照下面要求实施方案：
