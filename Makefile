.PHONY: format build test bench run init fix-owners
SHELL := /bin/bash
FILE ?= file_name
OWNER ?= $(shell whoami)
CLAUDE_USER ?= claudeuser
SETUP_SCRIPT_COMMIT := b02e0d4e11c04a80f774607d078c44481e332252
SETUP_SCRIPT_REPO := https://raw.githubusercontent.com/cihandeniz/config-files
SETUP_SCRIPT_URL := $(SETUP_SCRIPT_REPO)/$(SETUP_SCRIPT_COMMIT)/claude/setup-claudedev-sandbox.sh
SETUP_SCRIPT_SHA256 := 672571d8412c65d8dbeb429346c25e5a4a751398814c33411cfb9f345e057e21
SETUP_SCRIPT := .tmp/scripts/setup-claudedev-sandbox.sh
IMPL := tool
CTTT := $(IMPL)/bin/cttt
# The docs count too: cttt help carries them in the binary.
SOURCES := $(shell find $(IMPL)/src -name .claude -prune -o -name '*.cr' -print) $(IMPL)/shard.yml \
	$(shell find docs lang -name '*.md')
EXAMPLES := lang/examples
COLOR ?= auto
ARGS ?=

format:
	@(cd $(IMPL) && crystal tool format src spec bench)
build:
	@(cd $(IMPL) && shards build)
test:
	@(cd $(IMPL) && crystal spec)
bench:
	@(cd $(IMPL) && \
		crystal run --release bench/parse_bench.cr && \
		crystal run --release bench/run_bench.cr && \
		crystal run --release bench/inspect_bench.cr && \
		crystal run --release bench/list_bench.cr && \
		crystal run --release bench/change_bench.cr)
# make run: a menu on a terminal, its shows styled; make run SHOW=<show>
# COLOR=auto|always|never ARGS=... runs one directly, as make run alone does
# without a terminal. The inspect shows, on the examples: node, what map rules
# gave every target node; attribute, one attribute by ::x, with its misses;
# every-name, every name of a ref ID, with its misses and an override, cut by
# --limit; rule, what a rule touched; rule-misses, how a rule missed the nodes
# it could reach, narrowed to entities; id-hint, a selector that's a ref ID;
# unstyled, every-name again, as a pipe or NO_COLOR gets it.
run: $(CTTT)
	@show='$(SHOW)'; color='$(COLOR)'; \
	if [[ -z $$show && -z '$(ARGS)' && -t 0 ]]; then \
		PS3=$$'\nrun (number): '; \
		pick() { select show in "$$@"; do [[ -n $$show ]] && break; done; }; \
		pick run check inspect help error; \
		case $$show in \
			inspect) printf '\n'; pick node attribute every-name rule rule-misses id-hint unstyled;; \
			error) printf '\n'; pick error syntax-error warning;; \
		esac; \
		[[ -n $$show ]] || exit 0; \
		color=always; \
		printf '\n== make run SHOW=%s COLOR=always\n' $$show; \
	fi; \
	case $${show:-run} in \
		run) set --;; \
		check) set -- check;; \
		node) set -- inspect map '*';; \
		attribute) set -- inspect source 'ui-route::title' --misses;; \
		every-name) set -- inspect source 'Order/Approve' --id --misses --limit 3;; \
		unstyled) set -- inspect source 'Order/Approve' --id --misses --limit 3; color=never;; \
		rule) set -- inspect source rules/routes.ctts:10:3;; \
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

$(SETUP_SCRIPT):
	@mkdir -p $(dir $(SETUP_SCRIPT))
	@curl -fsSL $(SETUP_SCRIPT_URL) -o $(SETUP_SCRIPT)
	@echo "$(SETUP_SCRIPT_SHA256)  $(SETUP_SCRIPT)" | sha256sum -c - || (rm -f $(SETUP_SCRIPT) && exit 1)
	@chmod +x $(SETUP_SCRIPT)

init: $(SETUP_SCRIPT)
	@sudo $(SETUP_SCRIPT) --owner $(OWNER) --claude-user $(CLAUDE_USER) --repo $(CURDIR)

fix-owners: init
