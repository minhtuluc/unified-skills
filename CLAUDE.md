# Unified Agent Guidelines

<!-- ============================================================
     SECTION 1: BEHAVIORAL GUIDELINES (Karpathy)
     Áp dụng mọi lúc, mọi task — không cần gọi tên
     ============================================================ -->

## Behavioral Guidelines

Derived from Andrej Karpathy's observations on LLM coding pitfalls.
**Tradeoff:** These guidelines bias toward caution over speed.
For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently.
Weak criteria ("make it work") require constant clarification.

---

<!-- ============================================================
     SECTION 2: AGENT SKILLS (Matt Pocock)
     Chỉ kích hoạt khi được gọi bằng slash command
     ============================================================ -->

## Agent Skills

Skills are organized under `skills/`. Each skill is invoked by name.

### Engineering skills (daily code work)

| Skill | When to use |
|---|---|
| `/karpathy-guidelines` | Review hoặc refactor code theo 4 nguyên tắc trên |
| `/diagnose` | Debug hard bugs, performance regression |
| `/grill-with-docs` | Grilling session + cập nhật CONTEXT.md / ADRs |
| `/triage` | Triage issues qua state machine |
| `/improve-codebase-architecture` | Cứu codebase đang trở thành ball of mud |
| `/setup-matt-pocock-skills` | Setup lần đầu cho từng project |
| `/tdd` | Red-green-refactor loop |
| `/to-issues` | Tách plan/PRD thành GitHub issues dạng vertical slice |
| `/to-prd` | Tổng hợp conversation thành PRD → submit issue |
| `/zoom-out` | Hiểu broader context, map module + callers |
| `/prototype` | Throwaway prototype để kiểm tra thiết kế |

### Productivity skills (non-code workflow)

| Skill | When to use |
|---|---|
| `/caveman` | Giảm ~75% token, vẫn giữ kỹ thuật chính xác |
| `/grill-me` | Interview kỹ về plan trước khi làm |
| `/handoff` | Tóm tắt conversation cho agent tiếp theo |
| `/teach` | Dạy user một kỹ năng/concept qua nhiều session |
| `/write-a-skill` | Tạo skill mới đúng format |

> **Setup bắt buộc:** Lần đầu dùng trên mỗi project, chạy
> `/setup-matt-pocock-skills` để cấu hình issue tracker, triage labels,
> và domain docs. Các skill `to-issues`, `triage`, `diagnose`, `tdd`,
> `improve-codebase-architecture` cần config này mới hoạt động đúng.

---

**These guidelines are working if:** fewer unnecessary changes in diffs,
fewer rewrites due to overcomplication, clarifying questions come before
implementation rather than after mistakes.
