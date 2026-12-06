PREFIX := /usr
SHAREDIR := $(PREFIX)/share/quickshell/utumno
BINDIR := $(PREFIX)/bin

.PHONY: install uninstall

install:
	test -x monitor/d77-monitor && test -s monitor/eww.yuck && test -s monitor/eww.scss
	install -d $(DESTDIR)$(SHAREDIR)
	rsync -a --delete \
		--exclude='.git' \
		--exclude='.gitignore' \
		--exclude='.claude' \
		--exclude='Makefile' \
		--exclude='/bin' \
		./ $(DESTDIR)$(SHAREDIR)/
	install -d $(DESTDIR)$(BINDIR)
	sed 's|@SHAREDIR@|$(SHAREDIR)|' bin/utumno > $(DESTDIR)$(BINDIR)/utumno
	chmod 755 $(DESTDIR)$(BINDIR)/utumno

uninstall:
	rm -rf $(DESTDIR)$(SHAREDIR)
	rm -f $(DESTDIR)$(BINDIR)/utumno
