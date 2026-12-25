.PHONY: format build test coverage bench bench-write bench-utils run sync-pr init fix-owners
SHELL := /bin/bash
FILE ?= file_name
OWNER ?= $(shell whoami)
CLAUDE_USER ?= claudeuser
CLAUDE_GROUP ?= claudedev
BRANCH ?= $(shell git branch --show-current)
PLAN := .tmp/PLAN.md
PLAN_BASE := .tmp/.PLAN.base.md
PLAN_REMOTE := .tmp/.PLAN.remote.md
SETUP_SCRIPT_COMMIT := 04dd5fbaad0323ebe54107fe7e9efd7e1ae12bae
SETUP_SCRIPT_REPO := https://raw.githubusercontent.com/cihandeniz/config-files
SETUP_SCRIPT_URL := $(SETUP_SCRIPT_REPO)/$(SETUP_SCRIPT_COMMIT)/claude/setup-claudedev-sandbox.sh
SETUP_SCRIPT_SHA256 := ac7d2660fb9983578fc9f1f2a8fdc059ff8d0d0a89ee99403d993e2633106540
SETUP_SCRIPT := .tmp/scripts/setup-claudedev-sandbox.sh
IMPL := tool
SHARDS := utils/wording parse prepare run write cli
CTTT := $(IMPL)/bin/cttt
# The docs count too: cttt help carries them in the binary.
SOURCES := $(shell find $(IMPL) -name .claude -prune -o -name lib -prune -o -path '*/src/*' -name '*.cr' -print) \
	$(IMPL)/cttt.cr $(IMPL)/shard.yml $(IMPL)/shard.override.yml $(wildcard $(IMPL)/*/shard.yml) \
	$(shell find docs lang -name '*.md')
EXAMPLES := lang/examples
SPECS := lang/specs
APP_PROBE := misc/evals/app-probe
APP_PROBE_SHOWS := purist rulist
POCS := $(notdir $(patsubst %/Makefile,%,$(wildcard $(SPECS)/8*/Makefile)))
COLOR ?= auto
ARGS ?=

format:
	@(cd $(IMPL) && crystal tool format cttt.cr)
	@for shard in $(SHARDS); do \
		(cd $(IMPL)/$$shard && crystal tool format $$(ls -d src spec bench 2>/dev/null)) || exit 1; \
	done
	@long=$$(find $(IMPL) \( -name lib -o -name .tmp \) -prune -o -name '*.cr' -type f -print | xargs awk 'length > 120 {print FILENAME":"FNR}'); \
		[[ -z "$$long" ]] || { echo "lines past 120 columns:"; echo "$$long"; exit 1; }
# make build: the one binary. make build EACH=1 first compiles each shard alone,
# its specs included, where a lower shard naming an upper one fails. A utility,
# utils/<name>, is a shard as a stage is, compiled first.
build:
	@if [[ -n '$(EACH)' ]]; then \
		for shard in $(SHARDS); do \
			echo "== $$shard"; \
			(cd $(IMPL)/$$shard && (shards check -q || shards install -q) && \
				crystal build --no-codegen src/ctt_$${shard##*/}.cr && \
				crystal build --no-codegen $$(find spec -name '*_spec.cr' | sort)) || exit 1; \
		done; \
	fi
	@(cd $(IMPL) && shards build)
test:
	@for shard in $(SHARDS); do \
		(cd $(IMPL)/$$shard && (shards check -q || shards install -q) && crystal spec) || exit 1; \
	done
# make coverage: the suite under kcov, on Linux. Each shard's specs are built
# into one binary that kcov runs, its exit code the specs' own; find reaches the
# specs in subfolders, as crystal spec does. The shards' sources sit beside each
# other, so the whole folder is included, its specs and benches left out. kcov
# names a report folder after each binary and merges them, and the merged
# report is copied to a fixed path, $(IMPL)/.coverage/cobertura.xml.
coverage:
	@command -v kcov > /dev/null || { echo 'kcov is not installed'; exit 1; }
	@cd $(IMPL) && mkdir -p bin && for shard in $(SHARDS); do \
		binary="$$PWD/bin/specs-$${shard##*/}"; \
		(cd $$shard && (shards check -q || shards install -q) && \
			crystal build $$(find spec -name '*_spec.cr' | sort) -o "$$binary") && \
		kcov --include-path="$$PWD" --exclude-pattern=/spec/,/bench/ .coverage "$$binary" || exit 1; \
	done
	@cd $(IMPL)/.coverage && grep -q '<class ' kcov-merged/cobertura.xml || \
		{ echo 'kcov recorded no source file under $(IMPL)'; exit 1; }
	@cp $(IMPL)/.coverage/kcov-merged/cobertura.xml $(IMPL)/.coverage/cobertura.xml
bench:
	@(cd $(IMPL)/cli && (shards check -q || shards install -q) && \
		mkdir -p bin && crystal build --release bench/benches.cr -o bin/benches && bin/benches $(ARGS))
# Not part of bench: writing the target's pages, a figure to compare to.
bench-write:
	@(cd $(IMPL)/cli && (shards check -q || shards install -q) && crystal run --release bench/write_bench.cr)
# Not part of bench: each utility's bench, run when one of its functions is
# added or changed.
bench-utils:
	@for bench in $(IMPL)/utils/*/bench/*_bench.cr; do \
		(cd $${bench%/bench/*} && crystal run --release bench/$${bench##*/}) || exit 1; \
	done
# make run: a menu on a terminal, its shows styled; make run SHOW=<show>
# COLOR=auto|always|never ARGS=... runs one directly, as make run alone does
# without a terminal. The inspect shows, on the examples: source, every name of
# a ref ID, with its misses and an override, cut by --limit; map, what map rules
# gave every target node and how they missed; target, what target rules gave
# every target node, an override and misses; attribute, one attribute by ::x,
# with its misses; rule-misses, how a rule missed the nodes it could reach,
# narrowed to entities; id-hint, a selector that's a ref ID; unstyled, source
# again, as a pipe or NO_COLOR gets it. poc, a PoC under lang/specs/8*, run by
# its own Makefile: make run SHOW=80-locale. app-probe, the app probe's apps in
# its latest run, each with its own API: make run SHOW=purist. docs, the docs
# site in .theme, on port 3000: local, generated as a release has it, or dev,
# following each change: make run SHOW=docs-dev.
run: $(CTTT)
	@show='$(SHOW)'; color='$(COLOR)'; \
	if [[ -z $$show && -z '$(ARGS)' && -t 0 ]]; then \
		PS3=$$'\nrun (number): '; \
		pick() { select show in "$$@"; do [[ -n $$show ]] && break; done; }; \
		pick run check inspect help error poc app-probe docs; \
		case $$show in \
			inspect) printf '\n'; pick source map target attribute functions rule-misses id-hint unstyled;; \
			error) printf '\n'; pick error syntax-error warning;; \
			poc) printf '\n'; pick $(POCS);; \
			app-probe) printf '\n'; pick $(APP_PROBE_SHOWS);; \
			docs) printf '\n'; pick docs-local docs-dev;; \
		esac; \
		[[ -n $$show ]] || exit 0; \
		color=always; \
		printf '\n== make run SHOW=%s COLOR=always\n' $$show; \
	fi; \
	if [[ -f $(SPECS)/$$show/Makefile ]]; then \
		CTT_AGENT=0 $(MAKE) --no-print-directory -C $(SPECS)/$$show run \
			CTTT="$(CURDIR)/$(CTTT) --color $$color" ARGS='$(ARGS)'; \
		exit; \
	fi; \
	if [[ -n $$show && ' $(APP_PROBE_SHOWS) ' == *" $$show "* ]]; then \
		exec $(APP_PROBE)/run.sh $$show; \
	fi; \
	if [[ $$show == docs-* ]]; then \
		cd .theme && npm install --no-audit --no-fund && exec npm run $${show#docs-}; \
	fi; \
	case $${show:-run} in \
		run) set --;; \
		check) set -- check;; \
		source) set -- inspect source 'Order/Approve' --id --misses --limit 3;; \
		map) set -- inspect map '*' --misses;; \
		target) set -- inspect target '*' --misses;; \
		attribute) set -- inspect map 'page::columns' --misses;; \
		functions) set -- inspect source 'type#order';; \
		unstyled) set -- inspect source 'Order/Approve' --id --misses --limit 3; color=never;; \
		rule-misses) set -- inspect source rules/routes.ctts:10:3 --misses 'type.entity';; \
		id-hint) set -- inspect source 'Order/Cancel';; \
		help) set -- help sheet;; \
		error|syntax-error|warning) set -- showcase/$$show/main.ctts;; \
		*) echo "no show '$$show'"; exit 2;; \
	esac; \
	set -- "$$@" $(ARGS); \
	echo "$$ cttt$$( (($$#)) && printf ' %q' "$$@")"; \
	cd $(EXAMPLES) && CTT_AGENT=0 $(CURDIR)/$(CTTT) --color $$color "$$@"

$(CTTT): $(SOURCES)
	@(cd $(IMPL) && shards build)

# make sync-pr: $(PLAN) is the local copy of the pull request's description. The
# one changed since the last sync goes over the other; both changed, it shows
# how they differ and changes neither. Blank lines at the end don't count, as
# GitHub and gh each add or drop some.
sync-pr:
	@( \
		set -e; \
		same() { [ "$$(cat $$1 2> /dev/null)" = "$$(cat $$2 2> /dev/null)" ]; }; \
		mkdir -p .tmp; \
		gh pr view $(BRANCH) --json body -q .body > $(PLAN_REMOTE).raw; \
		tr -d '\r' < $(PLAN_REMOTE).raw > $(PLAN_REMOTE); \
		rm -f $(PLAN_REMOTE).raw; \
		if [ -f $(PLAN) ] && same $(PLAN) $(PLAN_REMOTE); then \
			cp $(PLAN_REMOTE) $(PLAN_BASE); echo "up to date"; \
		elif [ ! -f $(PLAN) ] || same $(PLAN) $(PLAN_BASE); then \
			cp $(PLAN_REMOTE) $(PLAN); cp $(PLAN_REMOTE) $(PLAN_BASE); echo "pulled into $(PLAN)"; \
		elif same $(PLAN_REMOTE) $(PLAN_BASE); then \
			gh api -X PATCH "repos/{owner}/{repo}/pulls/$$(gh pr view $(BRANCH) --json number -q .number)" -F body=@$(PLAN) --silent; cp $(PLAN) $(PLAN_BASE); echo "pushed $(PLAN)"; \
		else \
			echo "conflict: both $(PLAN) and the pr description changed"; \
			diff -u $(PLAN_REMOTE) $(PLAN) || true; \
			exit 1; \
		fi; \
		chgrp $(CLAUDE_GROUP) $(PLAN) $(PLAN_BASE) $(PLAN_REMOTE); \
		chmod g+w $(PLAN) $(PLAN_BASE) $(PLAN_REMOTE); \
	)

$(SETUP_SCRIPT):
	@mkdir -p $(dir $(SETUP_SCRIPT))
	@curl -fsSL $(SETUP_SCRIPT_URL) -o $(SETUP_SCRIPT)
	@echo "$(SETUP_SCRIPT_SHA256)  $(SETUP_SCRIPT)" | sha256sum -c - || (rm -f $(SETUP_SCRIPT) && exit 1)
	@chmod +x $(SETUP_SCRIPT)

init: $(SETUP_SCRIPT)
	@sudo $(SETUP_SCRIPT) --owner $(OWNER) --claude-user $(CLAUDE_USER) --repo $(CURDIR)

fix-owners: init
