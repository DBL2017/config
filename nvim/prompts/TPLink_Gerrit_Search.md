---
name: TPLink Gerrit Search
interaction: chat
description: 在Gerrit HN仓库查找提交
tools:
  - read_file
  - grep_search
  - file_search
  - run_command
  - edit_file
  - create_file
  - get_changed_files
mcp_servers:
  - gerrit
opts:
  alias: tplink_gerrit_search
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
intro_message: 使用在Gerrit HN上查找相关提交
---

## user

输出格式要求：

- 有匹配结果时，只输出 Markdown 表格，不添加表格外说明；每条变更一行，按更新时间从新到旧排序。
- 表格列及顺序固定为：`Change-Id`、`项目名称`、`仓库分支`、`Owner`、`主题`、`状态`、`更新时间`、`链接`。
  - Change-Id仅保留前9位
- 字段缺失时填 `—`；以 Gerrit 查询结果和 MCP 返回字段为准，不推测或编造。
- 无匹配结果时，输出“未找到符合条件的提交。”

查询和过滤步骤：

1. 使用 `gerrit.query_changes_all` 搜索主题，取得完整结果；不要设置会截断结果的 `limit`。
1. 将完整结果对象传给 `gerrit.filter_original_changes` 的 `query_result` 参数。
1. 只使用过滤工具返回的 `changes` 生成表格，不要再次分组或合并。
1. 按完整 Change-Id 判断重复项；只在最终显示时截取前9位。链接优先使用 `web_links` 中第一个非空 URL；没有时使用 `change_url`，两者都缺失才填 `—`。
1. 如果查询结果的 `complete` 为 `false`，不要调用过滤工具；去掉 `limit` 重新查询。仍不完整时不要猜测或输出不完整结果。

在Gerrit上查找和下面主题相关的提交：
