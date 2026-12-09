# Repo Guide

This repo stores a skill for macOS Mail.app integration.

## Public interface and internal backend

- `scripts/commands/` is the only public command surface. Run commands from the repo root with paths like `scripts/commands/<entity>/<action>.sh`.
- `scripts/applescripts/` is the internal backend. Do not call AppleScript files directly from skill instructions.
- Only commands listed in `SKILL.md` are public. Other scripts may exist for internal use or legacy cleanup.

## Goal

- Document AppleScript commands for Mail.app accurately.
- Keep the public `scripts/commands` interface accurate to the implemented behaviour.
- Prefer runnable examples over long prose.
- Treat email data as real user data. Never send messages without explicit user approval.

## Repo Layout

- `AGENTS.md`: this file; rules for coding agents.
- `SKILL.md`: the skill contract and usage instructions for agents.
- `README.md`: public project overview and installation notes.
- `Makefile`: targets `dictionary-mail`, `check`, `compile`, `test` (test-dictionary + test-smoke), `lint` (what CI used to run), `local-check`, `verify-local-check`.
- `scripts/commands/`: public shell interface. All commands return JSON by default.
- `scripts/commands/_lib/common.sh`: shared shell helpers, including `resolve_index` / `resolve_index_soft` and `resolve_attachments_or_error`.
- `scripts/commands/_lib/emlx.sh`: maps an Envelope Index ROWID to the RFC Message-ID by reading the on-disk `.emlx`. This is what lets a `search.sh` id be used with the commands that take an id.
- `scripts/commands/account/`: `list.sh`, `get.sh`, `exists.sh`, `check-mail.sh`.
- `scripts/applescripts/account/addresses.applescript`: the addresses an account may send as. `common.sh` wraps it as `account_addresses_raw` / `sender_allowed_or_error`, which is how `create.sh --from` refuses an identity the account does not own.
- `scripts/commands/mailbox/`: `list.sh`, `get.sh`, `count.sh`, `exists.sh`.
- `scripts/commands/message/`: `list.sh`, `get.sh`, `search.sh`, `exists.sh`, `create.sh`, `send.sh`, `reply.sh`, `forward.sh`, `move.sh`, `delete.sh`, `mark-read.sh`, `mark-unread.sh`, `flag.sh`, `unflag.sh`, `extract-name.sh`, `extract-address.sh`.
- `scripts/commands/signature/list.sh`, `scripts/commands/viewer/inbox.sh`, `scripts/commands/import/mailbox.sh`, `scripts/commands/url/mailto.sh`.
- `scripts/applescripts/account/`, `mailbox/`, `message/`, `signature/`, `viewer/`, `import/`, `url/`: internal AppleScript entrypoints.
- `scripts/tests/dictionary_contract.sh`: contract test against Mail.app scripting dictionary.
- `scripts/tests/smoke_mail.sh`: smoke test for the public command layer (skips when Mail.app is not available).
- `.github/workflows/ci-pr.yml`, `ci-main.yml`: CI on PR and push to main. They run no macOS job: they verify `.ci/local-check.json` with `vinitu/github-workflows` `workflow-verify-local-check.yml`.
- `scripts/local-check/`: copies of the shared local check scripts from `vinitu/github-workflows` `local-check/`, at the tag the workflows use.

## Source of Truth

- `make dictionary-mail` / `make dictionary-standard` for the live Mail.app scripting dictionary.
- Live checks with `osascript` against Mail.app.

## Pitfalls / Environment Limits

- Mail.app automation may need **Full Disk Access** for message history access (System Settings → Privacy & Security).
- SMTP send operations may require network connectivity and account configuration.
- Mailbox paths differ between account types (IMAP vs local).

## Safety Rules

- Treat email data as real user data.
- Write operations (send, delete, move, reply, forward, create) must be explicit and require user approval.
- Use the `CodexTest_` prefix for any test data and clean up after tests.

## Public Rule

- Run public commands from the repo root with `scripts/commands/...`.
- Do not call `scripts/applescripts` directly from the public contract.

## Validation

After making changes:

- run `make check` to ensure Mail.app and `jq` are available;
- run `make test` to run dictionary contract and smoke tests;
- run `make compile` to compile all AppleScript files (syntax check);
- update `SKILL.md` when command coverage changes;
- before a PR, commit the change, run `make local-check` (it runs `make lint` and records the pass) and commit `.ci/local-check.json`. CI only verifies that record; if `main` moves under an open PR, merge it and run `make local-check` again.

## Editing Rules

- Keep docs in simple English.
- Do not claim support for a feature unless it is verified with AppleScript and Mail.app.
- Keep `SKILL.md` and `README.md` about the public `scripts/commands` interface, not the internal AppleScript backend.
- Treat email data as real user data. Never send messages without explicit user approval.
