.PHONY: all clean spanish english cv-variants public-cv

# Output directory for PDFs
OUTPUT_DIR = CVs
TEMP_DIR = .temp

# Create output and temp directories if they don't exist
$(shell mkdir -p $(OUTPUT_DIR) $(TEMP_DIR))

# Compile both Spanish and English versions by default
all: spanish english

# Compile only Spanish version
spanish: $(OUTPUT_DIR)/Alejandro-Iglesias-Calvo-cv.pdf $(OUTPUT_DIR)/resume.pdf $(OUTPUT_DIR)/coverletter.pdf

# Compile only English version (with -eng suffix)
english: $(OUTPUT_DIR)/Alejandro-Iglesias-Calvo-cv-eng.pdf $(OUTPUT_DIR)/resume-eng.pdf $(OUTPUT_DIR)/coverletter-eng.pdf

# Compiler and directories
CC = xelatex
CV_DIR = MiCurriculum

# Source files
CV_SRCS_ES = $(shell find $(CV_DIR)/cv -name '*.tex')
CV_SRCS_EN = $(shell find $(CV_DIR)/cv-eng -name '*.tex')

# Common compiler flags
XELATEX_FLAGS = -interaction=nonstopmode -file-line-error -output-directory

# Reproducible public edition. The timestamp is 2026-12-17 00:00 UTC.
PUBLIC_BUILD = $(TEMP_DIR)/general
public-cv:
	@mkdir -p "$(PUBLIC_BUILD)"
	@set -e; cd "$(CV_DIR)/general"; \
	export TZ=UTC SOURCE_DATE_EPOCH="$${SOURCE_DATE_EPOCH:-1797465600}"; \
	for lang in es en; do \
		for pass in 1 2; do \
			$(CC) -no-shell-escape -halt-on-error -file-line-error -interaction=batchmode \
				-output-directory="../../$(PUBLIC_BUILD)" "$$lang.tex" || \
				{ tail -n 25 "../../$(PUBLIC_BUILD)/$$lang.log"; exit 1; }; \
		done; \
	done
	@python3 "$(CV_DIR)/general/check.py" "$(PUBLIC_BUILD)"
	@set -e; for lang in es en; do \
		mkdir -p "$(OUTPUT_DIR)/$$lang"; \
		cp "$(PUBLIC_BUILD)/$$lang.pdf" "$(OUTPUT_DIR)/$$lang/Alejandro-Iglesias-Calvo-CV.pdf"; \
	done

# Keep drafts away from the original CVs and from the legacy build targets.
CV_NAMES = $(addprefix Alejandro-Iglesias-Calvo-,cv cv-eng cv-lead cv-lead-eng)
VARIANT_BUILD = $(CURDIR)/$(TEMP_DIR)/cv-variants
REVIEW_DIR = $(CURDIR)/$(TEMP_DIR)/review

cv-variants:
	@mkdir -p "$(VARIANT_BUILD)" "$(REVIEW_DIR)"
	@set -e; cd "$(CV_DIR)"; \
	for name in $(CV_NAMES); do \
		echo "Compiling $$name.tex"; \
		$(CC) -no-shell-escape -halt-on-error -file-line-error -interaction=batchmode \
			-output-directory="$(VARIANT_BUILD)" "$$name.tex" || \
			{ tail -n 25 "$(VARIANT_BUILD)/$$name.log"; exit 1; }; \
	done
	@for name in $(CV_NAMES); do \
		cp "$(VARIANT_BUILD)/$$name.pdf" "$(REVIEW_DIR)/" || exit 1; \
	done

# Spanish version rules
$(OUTPUT_DIR)/resume.pdf: $(CV_DIR)/resume.tex $(CV_SRCS_ES) | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) resume.tex
	-cp $(TEMP_DIR)/resume.pdf $@

$(OUTPUT_DIR)/Alejandro-Iglesias-Calvo-cv.pdf: $(CV_DIR)/Alejandro-Iglesias-Calvo-cv.tex $(CV_SRCS_ES) | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) Alejandro-Iglesias-Calvo-cv.tex
	-cp "$(TEMP_DIR)/Alejandro-Iglesias-Calvo-cv.pdf" "$@"

$(OUTPUT_DIR)/coverletter.pdf: $(CV_DIR)/coverletter.tex | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) coverletter.tex
	-cp $(TEMP_DIR)/coverletter.pdf $@

# English version rules (with -eng suffix)
$(OUTPUT_DIR)/resume-eng.pdf: $(CV_DIR)/resume-eng.tex $(CV_SRCS_EN) | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) resume-eng.tex
	-cp $(TEMP_DIR)/resume-eng.pdf $@

$(OUTPUT_DIR)/Alejandro-Iglesias-Calvo-cv-eng.pdf: $(CV_DIR)/Alejandro-Iglesias-Calvo-cv-eng.tex $(CV_SRCS_EN) | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) Alejandro-Iglesias-Calvo-cv-eng.tex
	-cp "$(TEMP_DIR)/Alejandro-Iglesias-Calvo-cv-eng.pdf" "$@"

$(OUTPUT_DIR)/coverletter-eng.pdf: $(CV_DIR)/coverletter-eng.tex | $(OUTPUT_DIR)
	-cd $(CV_DIR) && $(CC) $(XELATEX_FLAGS) $(CURDIR)/$(TEMP_DIR) coverletter-eng.tex
	-cp $(TEMP_DIR)/coverletter-eng.pdf $@

# Create output directory
$(OUTPUT_DIR):
	@mkdir -p $(OUTPUT_DIR)

# Clean up all generated files
clean:
	rm -rf $(OUTPUT_DIR) $(TEMP_DIR)
	find . -type f \( -name '*.aux' -o -name '*.log' -o -name '*.out' -o -name '*.fls' \
	-o -name '*.fdb_latexmk' -o -name '*.synctex.gz' \) -delete
	rm -f $(CV_DIR)/*.pdf
	@echo "All generated files have been cleaned."
