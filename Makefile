# make: the output (Linux), the encoder program and the display helper (Windows programs, built with winegcc)
WINEGCC ?= winegcc -b x86_64-windows
CFLAGS ?= -O2
all: spatial-sink matpipe.exe helper/windows.devices.display.core.dll
spatial-sink: spatial-sink.c
	$(CC) $(CFLAGS) $(LDFLAGS) -Wall -Wextra -o $@ $< $$(pkg-config --cflags --libs libpipewire-0.3 alsa) -lm
matpipe.exe: matpipe.c
	$(WINEGCC) -O2 -o $@ $< -lole32 -lcombase
helper/windows.devices.display.core.dll: helper/display_stub.c helper/display_stub.def
	$(WINEGCC) -O2 -shared -o $@ $^ -lole32 -lcombase -ladvapi32 -lucrtbase
BIN ?= $(HOME)/.local/bin
install:
	mkdir -p $(BIN) && ln -sfn $(CURDIR)/highceiling $(BIN)/highceiling
uninstall:
	rm -f $(BIN)/highceiling
.PHONY: all install uninstall
