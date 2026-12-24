.PHONY: run
CTTT ?= cttt

# The api's run, then the ui's over its source, then the locale's over the UI.
run:
	@$(CTTT) ./api
	@$(CTTT) ./ui
	@$(CTTT) ./locale
