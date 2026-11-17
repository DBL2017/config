# Commit Message Rules

Use exactly one section per language: English first, then Chinese after one
blank line. Both titles must start with the same bracketed module or device
identifier, such as `[tplink-code-review]`; retain the square brackets in the
English title as well as the Chinese title. Include a body field only when its
content is supported by the staged diff; otherwise omit both its label and
value. The English and Chinese sections must contain the same supported
fields in the same order. Do not add Conventional Commit prefixes such as
`feat:` or `fix:`.

## Strict layout gate

Build the final message from retained blocks; never remove unsupported lines
from an already formatted message. A block is a title or a complete body field
(label followed immediately by its non-empty value lines). A bodyless section
contains only its title.

- Build each field block as `label + "\n" + value`; build each section by
  joining its title and supported field blocks with `"\n\n"`. Join the English
  and Chinese sections with `"\n\n"` as well.
- Join adjacent blocks with exactly one empty line (`\n\n`): between a title
  and its first field, between fields, and between the English and Chinese
  sections.
- Do not put empty lines inside a field block. Multiline values and numbered
  list items must be contiguous.
- Do not emit leading or trailing blank lines, whitespace-only lines, or more
  than one blank line between blocks. A single final newline is acceptable.
- Splitting the message on `"\n\n"` yields no empty blocks; each block is
  either one title or one complete field, with exactly two titles in total.
- Before returning or committing, check the rendered message against these
  rules. If the check fails, rebuild it from the retained blocks and check it
  again; never commit or return a message that fails the gate.

The labels below are literal: preserve spelling, capitalization, and square
brackets. Do not include template explanations or labels from other
categories.

## Bug fix

English title:

```text
[Module] Fix Bug BUG_ID: Description
```

English body; include only fields supported by the staged diff, in this order:

```text
[Issue Description]
<Describe the problem>

[Root Cause]
<Explain the root cause>

[Solution]
<Describe the fix>

[Test Scope]
<List test details only when explicitly supported by the staged diff>
```

Chinese title and body; include only fields supported by the staged diff, in
the same order:

```text
[Module] Fix Bug BUG_ID: 描述

[问题描述]
<描述问题现象>

[问题原因]
<说明问题根源>

[解决方案]
<描述修复方案>

[自测内容]
<仅在暂存区明确提供时列出测试要点>
```

The module name and Bug ID must match across titles. Keep the module name
unchanged in Chinese; never replace it with `[模块名]`. If the staged diff
does not provide a Bug ID, omit the `Fix Bug BUG_ID:` part of the title and
keep the module identifier and description. Do not guess an ID or use a
missing-information marker. If the diff does not establish the required
module identifier or description, ask the user rather than inventing one.
Keep both titles within 65 characters; if the module name and description
cannot fit, shorten the description rather than exceeding the limit.

Bug issue-description lines must not exceed 70 characters. Keep every body
field only when its content is supported by the staged diff, preserving the
listed order and omitting unsupported labels entirely. Include a root cause
only when it is explicitly stated in the diff; do not present an inference as
fact. A staged test change may support describing tests added or modified, but
does not prove they were run or passed. Never emit empty values or
missing-information placeholders.

Allowed labels (use only the supported subset):

- English: `Issue Description`, `Root Cause`, `Solution`, `Test Scope`
- Chinese: `问题描述`, `问题原因`, `解决方案`, `自测内容`

## Device adaptation

English title:

```text
[Device Model] Description
```

English body; include only fields supported by the staged diff, in this order:

```text
[Model Adaptation]
<Describe the device-specific adaptation>

[Test Scope]
<List test details explicitly supported by the staged diff>
```

Chinese title and body; include only fields supported by the staged diff, in
the same order:

```text
[Device Model] 描述

[机型适配]
<描述机型适配内容>

[自测内容]
<列出暂存区明确提供的测试要点>
```

Keep the device model identical in both titles; do not use `[机型名]` as a
placeholder. If the staged diff does not identify the device model or
description, ask the user rather than inventing one or leaving an empty
identifier. Include adaptation and test fields only when their content is
supported by the diff; omit unsupported labels entirely. Test code may support
describing tests added or modified, but not claiming they were run or passed.
Keep both titles within 65 characters.

Allowed labels (use only the supported subset):

- English: `Model Adaptation`, `Test Scope`
- Chinese: `机型适配`, `自测内容`

## Feature

English title:

```text
[Module] Description
```

English body; include only fields supported by the staged diff, in this order:

```text
[Requirement]
<Describe the requirement; include Ref: TLXXXX only if present in the diff>

[Test Scope]
<List test details explicitly supported by the staged diff>
```

Chinese title and body; include only fields supported by the staged diff, in
the same order:

```text
[Module] 描述

[需求]
<描述需求；仅在暂存区提供时包含 Ref: TLXXXX>

[自测内容]
<列出暂存区明确提供的测试要点>
```

Keep the module name identical in both titles; do not use `[模块名]` as a
placeholder. If the staged diff does not establish the required module
identifier or title description, ask the user rather than inventing one.
Include a `Ref: TLXXXX` reference only when it appears in the staged diff.
Include requirement and test fields only when their content is supported by
the diff; omit unsupported labels entirely. Test code may support describing
tests added or modified, but not claiming they were run or passed.

Allowed labels (use only the supported subset):

- English: `Requirement`, `Test Scope`
- Chinese: `需求`, `自测内容`

## Final consistency check

- Each title is at most 65 characters.
- English and Chinese titles identify the same module or device, category,
  and Bug ID where applicable.
- Every adjacent title or field block, including the English and Chinese
  sections, is separated by exactly one blank line; no blank line occurs
  inside a field block.
- The English and Chinese sections contain the same supported fields, in the
  order shown above, using only their category's allowed labels.
- Omit unsupported fields entirely, including their labels; do not emit empty
  values or missing-information placeholders. If no body fields are supported,
  include titles only.
- No test, requirement, root-cause, or device detail is inferred from code
  behavior unless that fact is explicitly present in the staged diff.
- Do not claim tests were run or passed unless the staged diff explicitly
  records that result.
