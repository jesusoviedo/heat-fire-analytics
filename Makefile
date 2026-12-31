.DEFAULT_GOAL := ayuda

.PHONY: ayuda

## Lista los comandos
ayuda:
	@awk '/^## / { texto = substr($$0, 4); next } \
		/^[a-z-]+:/ && texto { split($$0, regla, ":"); printf "  make %-20s %s\n", regla[1], texto } \
		{ texto = "" }' $(MAKEFILE_LIST)
