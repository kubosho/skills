---
name: anti-slop-comment
description: Avoid code comments by changing the structure or adding tests and lint rules. Use when writing, reviewing, or cleaning up code comments, or when deciding whether a comment is worth keeping.
model: opus
---

Default to no comment. The compiler, tests, and linter reject wrong code, but comments pass no checks. They paraphrase the code, become false when only the code changes, and stay behind when the code is deleted.

If the user asks for a comment, write it and apply only the rules on its content. Temporary comments another skill uses to talk to the user (such as the `devnavi-*` skills) are out of scope.

## Remove the need for the comment first

Before writing a comment inside an implementation, stop at the first step that works:

1. **Change the structure** so the code needs no comment: rename, use a type or schema constraint, or remove the workaround.
2. **Enforce it with a test or lint rule** that fails when someone breaks it. If the reason matters, put it in the test name or the lint message.
3. **Write a comment** only when neither step is available.

```python
# AI slop: the comment is the only thing protecting the value
# Admin tokens must expire in 5 min, not the default 60
grant_access(user, "admin", ttl=300)

# Intentional
grant_access(user, "admin", ttl=ADMIN_TOKEN_TTL_SECONDS)

def test_admin_token_expires_after_5_minutes_to_limit_leak_exposure(): ...
```

Steps 1 and 2 have limits:

- **Do not extract a function with only one call site to replace a comment.** Rename what exists, or name a constant, even if only one place refers to it.
- **Do not test implementation details to replace a comment.** If no test of observable behavior can catch the change, go to step 3.
- **Do not reach beyond the code the task touches.** Propose the change to the user and go to the next step.

## Keep only what prevents a mistake

A comment that reaches step 3 must also prevent a mistake: without it, a future editor could break the code or switch to a rejected implementation, believing it is an ordinary change.

```go
// Intentional: no test here can reproduce the provider's production behavior
// The provider's production API drops concurrent captures for one merchant.
// Its sandbox accepts them, so tests pass even if this loop is parallelized.
for _, p := range payments {
    if err := client.Capture(ctx, p.ID); err != nil {
        return fmt.Errorf("capture %s: %w", p.ID, err)
    }
}
```

## Delete comments that paraphrase the code below

```python
# AI slop
# Check if user is admin
if user.role == "admin":
```

If the comment compensates for an unclear name or an unexplained return value, fix the name.

## Limit doc comments to the caller's contract

A doc comment on an interface or public function states what callers rely on and the signature cannot express. Write it even when a test covers the behavior, because callers read the declaration, not the test. If a type can express the contract, use the type.

```go
// AI slop: paraphrases the signature and narrates the implementation
// GetUsageStats reads one aggregate record per user.
// Users with no activity have no record, which is the initial
// state rather than an error, so existence is returned as a bool.
GetUsageStats(ctx context.Context, userID string) (*UsageStats, bool, error)

// Intentional
// GetUsageStats returns false when the user has no activity yet. This is not an error.
GetUsageStats(ctx context.Context, userID string) (*UsageStats, bool, error)
```

Do not match the length or structure of the neighboring declaration's comment. If the project's linter requires a doc comment and there is no contract to add, summarize the function in one sentence.

## Keep each fact at its source layer

If the interface doc comment, the schema, or the type already states a fact, do not repeat it at the call site, however much effort it took you to verify.

## Verify claims before writing them

Readers accept a comment without re-checking it, so write only claims you have checked or can cite a source for. For a claim of correspondence ("matches the table in docs/..."), prefer a test that compares the two, because the claim can become false later.

## Make each sentence one precise claim

```go
// AI slop: em dash joins two claims. "still work" is vague.
// Old cursors without an ID still work — they just lose the tie-breaker.

// Intentional
// Cursors without an ID are accepted.
// They may skip or duplicate rows on timestamp collisions.
```

Do not chain claims with semicolons either.

## Handle existing comments

- **When changing or deleting code**, update or delete the comments that describe it. Leave unrelated comments alone.
- **When asked to clean up or audit comments**, apply this skill to every comment in the requested scope.
- **When a test, lint rule, or structure change can replace a comment inside an implementation**, keep the comment until the replacement exists.

## Constraints

- **No section headers** such as `// Validation`.
- **No TODO comments** for things to implement now. Report deferred work to the user.
