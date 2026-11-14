.PHONY: format build test bench run init fix-owners
SHELL := /bin/bash
FILE ?= file_name
OWNER ?= $(shell whoami)
CLAUDE_USER ?= claudeuser
SETUP_SCRIPT_COMMIT := b02e0d4e11c04a80f774607d078c44481e332252
SETUP_SCRIPT_URL := https://raw.githubusercontent.com/cihandeniz/config-files/$(SETUP_SCRIPT_COMMIT)/claude/setup-claudedev-sandbox.sh
SETUP_SCRIPT_SHA256 := 672571d8412c65d8dbeb429346c25e5a4a751398814c33411cfb9f345e057e21
SETUP_SCRIPT := .tmp/scripts/setup-claudedev-sandbox.sh
IMPL := tool
CTTT := $(IMPL)/bin/cttt
# The docs count too: cttt help carries them in the binary.
SOURCES := $(shell find $(IMPL)/src -name .claude -prune -o -name '*.cr' -print) $(IMPL)/shard.yml $(shell find docs lang -name '*.md')
SAMPLE := lang/examples
ARGS ?=
# make run: a menu on a terminal; make run SHOW=<one of SHOWS> COLOR=auto|always|never
# runs one directly, and so does make run alone without a terminal (SHOW=cttt).
SHOW ?=
COLOR ?= auto
SHOWS := cttt check inspect attribute every-name rule id-hint help error syntax-error warning
# make run's menu: a show, or a group picked from its own submenu.
MENU := cttt check inspect help error
MENU_inspect := inspect attribute every-name rule id-hint
MENU_error := error syntax-error warning
# Shows whose output has no styling, so the menu doesn't ask.
UNSTYLED := help
SHOW_cttt :=
SHOW_check := check
# inspect, on the sample: what a node got; one attribute, by ::x, with its
# misses; every name of a ref ID, with its misses and an override, cut by
# --limit; what a rule touched; a selector that's a ref ID.
SHOW_inspect := inspect source 'type\#order'
SHOW_attribute := inspect source 'ui-route::title' --misses
SHOW_every-name := inspect source 'Order.Approve' --id --misses --limit 10
SHOW_rule := inspect source rules/routes.ctts:10:3
SHOW_id-hint := inspect source 'Order.Cancel'
# help, as people get it: a topic, its links as commands.
SHOW_help := help sheet
SHOW_error := showcase/error/main.ctts
SHOW_syntax-error := showcase/syntax-error/main.ctts
SHOW_warning := showcase/warning/main.ctts
close := )

format:
	@(cd $(IMPL) && crystal tool format src spec bench)
build:
	@(cd $(IMPL) && shards build)
test:
	@(cd $(IMPL) && crystal spec)
bench:
	@(cd $(IMPL) && crystal run --release bench/parse_bench.cr && crystal run --release bench/run_bench.cr && crystal run --release bench/inspect_bench.cr && crystal run --release bench/list_bench.cr)
run: $(CTTT)
ifeq ($(SHOW)$(ARGS),)
	@if [ -t 0 ]; then \
		PS3=$$'\nrun (number): '; \
		select show in $(MENU); do [[ -n $$show ]] && break; done; \
		[[ -z $$show ]] && exit 0; \
		case $$show in $(foreach group,inspect error,$(group)$(close) printf '\n'; select show in $(MENU_$(group)); do [[ -n $$show ]] && break; done;;) esac; \
		[[ -z $$show ]] && exit 0; \
		color=never; \
		if [[ ! " $(UNSTYLED) " =~ " $$show " ]]; then \
			read -rp 'styled? [Y/n] ' styled; \
			color=always; [[ $$styled == [nN]* ]] && color=never; \
		fi; \
		case $$show in $(foreach show,$(SHOWS),$(show)$(close) args=($(SHOW_$(show)));;) esac; \
		shown=cttt; for arg in "$${args[@]}"; do [[ $$arg =~ ^[A-Za-z0-9._/:=-]+$$ ]] && shown+=" $$arg" || shown+=" '$$arg'"; done; \
		printf '\n== make run SHOW=%s COLOR=%s\n$$ %s\n' $$show $$color "$$shown"; \
		cd $(SAMPLE) && CTT_AGENT=0 $(CURDIR)/$(CTTT) "$${args[@]}" --color $$color; \
	else \
		$(MAKE) --no-print-directory run SHOW=cttt; \
	fi
else
	$(if $(filter $(or $(SHOW),cttt),$(SHOWS)),,$(error SHOW must be one of: $(SHOWS)))
	@printf '%s\n' "$$ $(strip cttt $(SHOW_$(or $(SHOW),cttt)) $(ARGS))"
	@(cd $(SAMPLE) && CTT_AGENT=0 $(CURDIR)/$(CTTT) $(SHOW_$(or $(SHOW),cttt)) --color $(COLOR) $(ARGS))
endif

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
