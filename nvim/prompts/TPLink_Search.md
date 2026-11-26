---
name: TPLink Search
interaction: chat
description: 在Confluence上查找资料
tools:
  - read_file
  - grep_search
  - file_search
  - run_command
  - edit_file
  - create_file
  - get_changed_files
mcp_servers:
  - mcp-atlassian
  - auth-fetch
skills:
  - skl-tplink-auth-web-fetch
opts:
  alias: tplink_search
  is_slash_cmd: false
  auto_submit: false
  approval_mode: yolo
  user_prompt: false
  stop_context_insertion: false
  ignore_system_prompt: true
  is_workflow: false
  adapter:
    name: copilot_acp
  modes:
    - n
    - v
intro_message: 使用 `skl-tplink-auth-web-fetch` skill 在confluence、atlassian上查找相关资料。
---

## system

使用 `skl-tplink-auth-web-fetch` skill 在confluence、atlassian上查找相关资料。

## user

使用 `skl-tplink-auth-web-fetch` skill 在confluence、atlassian上查找相关资料。

查找和下面主题相关的内容：
