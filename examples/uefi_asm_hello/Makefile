FASM ?= fasm

all: hello.efi

hello.efi: hello.asm efi.inc
	$(FASM) hello.asm hello.dll
	cp hello.dll hello.efi

img: hello.efi
	./build.sh

clean:
	rm -f hello.dll hello.efi uefi-hello.img

.PHONY: all img clean
