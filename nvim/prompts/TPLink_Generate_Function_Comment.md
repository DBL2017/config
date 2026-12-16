---
name: TPLink Generate Function Comment
interaction: chat
description: 为选中的 C/C++ 函数生成嵌入式 Linux 风格注释
skills:
  - tplink-generate-function-comment
opts:
  alias: tplink_generate_function_comment_chat
  is_slash_cmd: true
  auto_submit: false
  user_prompt: false
  stop_context_insertion: true
  ignore_system_prompt: true
  adapter:
    name: copilot_acp
  modes:
    - v
intro_message: 使用 tplink-generate-function-comment skill 生成函数注释
---

## user

请直接调用 `tplink-generate-function-comment` skill，为用户提供的 C/C++ 函数声明或实现生成注释。
函数分析规则与严格输出格式以该 skill 为唯一规范来源；不要在本 prompt 重复定义、弱化或覆盖 skill 中的要求。
仅根据选中的代码生成注释，不要修改源代码；如果输入不足或目标不明确，按 skill 要求处理。

请为以下函数生成注释：

```${context.filetype}
${context.code}
```
