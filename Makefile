# Make targets for the book. Run from the book folder.
#   make tools-tables   rebuild Appendix B's tables from tools.yml (after editing it)
#   make check          check-setup, check-jobs, check-refs, then tools.yml and that the generated tables are current
#   make check-setup    check setup/ (catch-up script inputs) against the chapters
#   make check-jobs     run Chapter 20's download job with fake tools that fail
#   make check-refs     find cross-references that Pandoc reads as list markers
#   make book           render the book into _book/

.PHONY: all tools-tables check check-setup check-jobs check-refs book

all: tools-tables check book

tools-tables:
	Rscript scripts/appB_tool_tables.R

check: check-setup check-jobs check-refs
	Rscript tests/check-tools.R

check-setup:
	Rscript tests/check-setup.R

check-jobs:
	bash tests/ch20-job.sh

check-refs:
	python3 tests/check-refs.py

book:
	quarto render
