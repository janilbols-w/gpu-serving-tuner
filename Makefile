# Build release artifacts: make dist VERSION=2.2.1
VERSION ?= 2.2.1
NAME := gpu-serving-tuner
OUT := $(abspath ../../dist)

.PHONY: dist clean check

check:
	@for file in install.sh scripts/*.sh; do bash -n "$$file"; done
	@python3 -c "import ast, pathlib; [ast.parse(p.read_text()) for p in pathlib.Path('scripts').glob('*.py')]"
	@python3 -c "import csv; list(csv.DictReader(open('examples/table-schema.example.csv', newline='')))"
	@! grep -RInE --exclude-dir=.git --exclude=Makefile '(BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|gh[pousr]_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_-]{20,}|xox[baprs]-[A-Za-z0-9-]+)' .
	@! grep -RInE --exclude-dir=.git --exclude=Makefile '(/data_ssd|/Users/[^<[:space:]]|/home/[^<[:space:]]|server[0-9]+|(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)[0-9]+\.[0-9]+)' .
	@! grep -RInE --exclude-dir=.git --exclude=Makefile '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}' .
	@! grep -RInE --exclude-dir=.git --exclude=Makefile '(ali_sglang|hz_home|ali-team|deepseek_v4|kimi-k3|glm-5\.3)' .

dist: check
	mkdir -p $(OUT)
	rm -f $(OUT)/$(NAME)-$(VERSION).tar.gz $(OUT)/$(NAME)-$(VERSION).zip
	tar -czf $(OUT)/$(NAME)-$(VERSION).tar.gz -C .. --exclude='$(NAME)/.git' --exclude='*/.DS_Store' --exclude='*/__pycache__/*' --exclude='*.pyc' $(NAME)
	cd .. && zip -qr $(OUT)/$(NAME)-$(VERSION).zip $(NAME) -x '*/.DS_Store' '*/__pycache__/*' '*/.git/*' '*.pyc'
	cd $(OUT) && shasum -a 256 $(NAME)-$(VERSION).tar.gz $(NAME)-$(VERSION).zip > SHA256SUMS.txt
	@echo "artifacts in $(OUT)"

clean:
	rm -f $(OUT)/$(NAME)-*.tar.gz $(OUT)/$(NAME)-*.zip $(OUT)/SHA256SUMS.txt
