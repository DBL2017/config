---
name: Generate Digest
interaction: chat
description: 按摘要技能总结当前 Buffer 或选区
tools:
  - run_command
  - read_file
  - edit_file
  - delete_file
  - create_file
  - grep_search
  - file_search
  - get_changed_files
skills:
  - generate-digest
opts:
  alias: generate_digest
  auto_submit: false
  user_prompt: false
  stop_context_insertion: true
  is_slash_cmd: true
  ignore_system_prompt: true
  adapter:
    name: copilot_acp
  modes:
    - n
intro_message: Welcome to generate digest!
---

## system

请直接调用 `generate-digest` skill，为用户提供的内容生成摘要。
摘要规则与输出格式（包括发送前的格式门禁）以该 skill 为唯一规范来源；
不要在本 prompt 重复定义、弱化或覆盖 skill 中的要求。
以用户明确提供的内容或当前选区为目标；如果内容不可用，按 skill
要求请求用户提供内容，不要猜测。

## user

请对下面内容生成摘要

#{buffer}
