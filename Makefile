.PHONY: format build test bench run init fix-owners
SHELL := /bin/bash
FILE ?= file_name
OWNER ?= $(shell whoami)
CLAUDE_USER ?= claudeuser
SETUP_SCRIPT_COMMIT := b02e0d4e11c04a80f774607d078c44481e332252
SETUP_SCRIPT_URL := https://raw.githubusercontent.com/cihandeniz/config-files/$(SETUP_SCRIPT_COMMIT)/claude/setup-claudedev-sandbox.sh
SETUP_SCRIPT_SHA256 := 672571d8412c65d8dbeb429346c25e5a4a751398814c33411cfb9f345e057e21
SETUP_SCRIPT := .tmp/scripts/setup-claudedev-sandbox.sh
IMPL := cli
BAKE := $(IMPL)/bin/bake
SOURCES := $(shell find $(IMPL)/src -name .claude -prune -o -name '*.cr' -print) $(IMPL)/shard.yml
SAMPLE := sample
ARGS ?=
# make run: a menu on a terminal; make run SHOW=<one of SHOWS> COLOR=auto|always|never
# runs one directly, and so does make run alone without a terminal (SHOW=bake).
SHOW ?=
COLOR ?= auto
SHOWS := bake check inspect inspect-property every-miss nothing-matches error warning
# make run's menu: bake, or a group picked from its own submenu.
MENU := bake check inspect error
MENU_inspect := inspect inspect-property every-miss nothing-matches
MENU_error := error warning
SHOW_bake :=
SHOW_check := check
SHOW_inspect := inspect annotations 'type\#order method::dangerous' --misses
SHOW_inspect-property := inspect annotations 'type::ui-route' title --misses
SHOW_every-miss := inspect annotations 'method\#approve' --misses
SHOW_nothing-matches := inspect annotations 'type\#nope'
SHOW_error := showcase/error/main.bake
SHOW_warning := showcase/warning/main.bake
close := )

format:
	@(cd $(IMPL) && crystal tool format src spec bench)
build:
	@(cd $(IMPL) && shards build)
test:
	@(cd $(IMPL) && crystal spec)
bench:
	@(cd $(IMPL) && crystal run --release bench/parse_bench.cr && crystal run --release bench/run_bench.cr && crystal run --release bench/inspect_bench.cr)
run: $(BAKE)
ifeq ($(SHOW)$(ARGS),)
	@if [ -t 0 ]; then \
		PS3=$$'\nrun (number): '; \
		select show in $(MENU); do [[ -n $$show ]] && break; done; \
		[[ -z $$show ]] && exit 0; \
		case $$show in $(foreach group,inspect error,$(group)$(close) printf '\n'; select show in $(MENU_$(group)); do [[ -n $$show ]] && break; done;;) esac; \
		[[ -z $$show ]] && exit 0; \
		read -rp 'styled? [Y/n] ' styled; \
		color=always; [[ $$styled == [nN]* ]] && color=never; \
		printf '\n== make run SHOW=%s COLOR=%s\n' $$show $$color; \
		case $$show in $(foreach show,$(SHOWS),$(show)$(close) args=($(SHOW_$(show)));;) esac; \
		cd $(SAMPLE) && BAKE_AGENT=0 ../$(BAKE) "$${args[@]}" --color $$color; \
	else \
		$(MAKE) --no-print-directory run SHOW=bake; \
	fi
else
	$(if $(filter $(or $(SHOW),bake),$(SHOWS)),,$(error SHOW must be one of: $(SHOWS)))
	@(cd $(SAMPLE) && BAKE_AGENT=0 ../$(BAKE) $(SHOW_$(or $(SHOW),bake)) --color $(COLOR) $(ARGS))
endif

$(BAKE): $(SOURCES)
	@(cd $(IMPL) && shards build)

$(SETUP_SCRIPT):
	@mkdir -p $(dir $(SETUP_SCRIPT))
	@curl -fsSL $(SETUP_SCRIPT_URL) -o $(SETUP_SCRIPT)
	@echo "$(SETUP_SCRIPT_SHA256)  $(SETUP_SCRIPT)" | sha256sum -c - || (rm -f $(SETUP_SCRIPT) && exit 1)
	@chmod +x $(SETUP_SCRIPT)

init: $(SETUP_SCRIPT)
	@sudo $(SETUP_SCRIPT) --owner $(OWNER) --claude-user $(CLAUDE_USER) --repo $(CURDIR)

fix-owners: init
