# Make targets for the book. Run from the book folder.
#   make tools-tables   rebuild Appendix B's tables from tools.yml (after editing it)
#   make check          check tools.yml, and that the generated tables are current
#   make check-setup    check setup/ (catch-up script inputs) against the chapters
#   make book           render the book into _book/

.PHONY: all tools-tables check check-setup book

all: tools-tables check book

tools-tables:
	Rscript scripts/appB_tool_tables.R

check:
	Rscript tests/check-tools.R

# Not part of `check` until the chapters use the one-folder layout (plan step 5).
check-setup:
	Rscript tests/check-setup.R

book:
	quarto render
