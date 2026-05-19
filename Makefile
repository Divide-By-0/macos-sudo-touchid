PREFIX ?= /usr/local
BINDIR := $(PREFIX)/bin

.PHONY: install
install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 sudo-touchid-fix "$(DESTDIR)$(BINDIR)/sudo-touchid-fix"
	install -m 0755 tsudo "$(DESTDIR)$(BINDIR)/tsudo"
