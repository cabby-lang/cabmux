# cabmux: tiling in a terminal, in Cabby.
CABBY ?= cabby
PREFIX ?= /usr/local

cabmux: src/*.cby
	$(CABBY) -c src/cabmux.cby -o cabmux

check:
	$(CABBY) --check src/cabmux.cby
	$(CABBY) --style src/cabmux.cby

test: cabmux
	tests/run.sh ./cabmux

install: cabmux
	install -Dm755 cabmux $(DESTDIR)$(PREFIX)/bin/cabmux

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabmux

clean:
	rm -f cabmux

.PHONY: check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabmux: $(CABBY_BUILT)
