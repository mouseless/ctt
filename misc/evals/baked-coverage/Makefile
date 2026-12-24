.PHONY: run
CTTT ?= cttt

# The api's run, then the ui's over its source, then the locale's over the UI,
# whose old files go first: the locale run reads every page it finds.
run:
	@$(CTTT) ./api
	@rm -rf ./locale/sources/ui
	@$(CTTT) ./ui
	@$(CTTT) ./locale
