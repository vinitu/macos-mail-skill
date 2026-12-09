.PHONY: dictionary dictionary-mail dictionary-standard compile check test test-dictionary test-smoke lint local-check verify-local-check test-local-check

dictionary:
	@printf '### Mail.app\n'
	@$(MAKE) --no-print-directory dictionary-mail
	@printf '\n### CocoaStandard.sdef\n'
	@cat /System/Library/ScriptingDefinitions/CocoaStandard.sdef

# sdef needs full Xcode; with only the Command Line Tools, read the dictionary
# file Mail.app ships.
dictionary-mail:
	@sdef /System/Applications/Mail.app 2>/dev/null || cat /System/Applications/Mail.app/Contents/Resources/Mail.sdef

dictionary-standard:
	@cat /System/Library/ScriptingDefinitions/CocoaStandard.sdef

compile:
	@set -euo pipefail; \
	find scripts/applescripts -name '*.applescript' -print | while IFS= read -r file; do \
		osacompile -o /tmp/$$(echo "$$file" | tr '/' '_' | sed 's/\.applescript$$/.scpt/') "$$file" || exit 1; \
	done; \
	find tests scripts/commands -name '*.sh' -print | while IFS= read -r file; do \
		bash -n "$$file" || exit 1; \
	done

check:
	@command -v jq >/dev/null || { echo "check: jq is required"; exit 1; }
	@osascript -e 'tell application "Mail" to get name' >/dev/null || { echo "check: Mail.app not available"; exit 1; }
	@echo "Mail.app and jq are available"

test: test-dictionary test-smoke

test-dictionary:
	@bash tests/dictionary_contract.sh

test-smoke:
	@bash tests/smoke_mail.sh

# The checks CI ran on a macOS runner. They read no mail and change nothing:
# the smoke test (real Mail.app data) stays a separate, manual `make test-smoke`.
lint: compile test-dictionary test-local-check
	@set -euo pipefail; \
	for path in AGENTS.md LICENSE README.md SKILL.md Makefile tests/dictionary_contract.sh tests/smoke_mail.sh scripts/applescripts/account/list.applescript scripts/applescripts/mailbox/list.applescript scripts/commands/account/list.sh scripts/commands/mailbox/list.sh scripts/commands/message/get.sh; do \
		[ -f "$$path" ] || { echo "lint: missing $$path"; exit 1; }; \
	done; \
	head -1 SKILL.md | grep -q '^---' || { echo "lint: SKILL.md must start with YAML frontmatter"; exit 1; }; \
	grep -q '^name:' SKILL.md || { echo "lint: SKILL.md frontmatter needs name:"; exit 1; }; \
	grep -q '^description:' SKILL.md || { echo "lint: SKILL.md frontmatter needs description:"; exit 1; }; \
	if command -v shellcheck >/dev/null 2>&1; then \
		find scripts tests -name '*.sh' -exec shellcheck -S warning {} +; \
	else \
		echo "lint: shellcheck not installed, skipped"; \
	fi; \
	echo "lint: ok"

# CI does not run on macOS: run the checks here and commit the record.
# Shared scripts from vinitu/github-workflows local-check/ (v1.2.0).
local-check:
	scripts/local-check/local-check.sh make lint

verify-local-check:
	scripts/local-check/verify-local-check.sh HEAD

test-local-check:
	scripts/local-check/local-check-test.sh
