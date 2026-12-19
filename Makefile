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
