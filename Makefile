# Make targets for the book. Run from the book folder.
#   make tools-tables   rebuild Appendix B's tables from tools.yml (after editing it)
#   make check          check tools.yml, and that the generated tables are current
#   make book           render the book into _book/

.PHONY: all tools-tables check book

all: tools-tables check book

tools-tables:
	Rscript scripts/appB_tool_tables.R

check:
	Rscript tests/check-tools.R

book:
	quarto render
