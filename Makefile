# Builds the 3GPP AMR-WB codec shared library loaded by amrwb.py:
# libamrwb.dylib on macOS, libamrwb.so on Linux.
# Usage: make          make clean

# gnu89: the sources predate C99.
# -ffp-contract=off: no fused multiply-add, closer to the reference x86 results.
CFLAGS  = -O2 -std=gnu89 -ffp-contract=off -fno-strict-aliasing -w
BUILD   = build

ifeq ($(shell uname -s),Darwin)
CC      = clang
LIB     = libamrwb.dylib
LDFLAGS = -dynamiclib
else
CC      = gcc
LIB     = libamrwb.so
# -fcommon: the sources define some globals (e.g. dhf) in more than one file.
CFLAGS += -fPIC -fcommon
LDFLAGS = -shared
endif

SRC     = $(wildcard c-code/lib_amr/*.c c-code/common/*.c)
HEADERS = $(wildcard c-code/include/*.h c-code/lib_amr/*.h)

$(LIB): $(SRC:%.c=$(BUILD)/%.o)
	$(CC) $(LDFLAGS) $^ -lm -o $@

$(BUILD)/%.o: %.c $(HEADERS)
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(BUILD) libamrwb.dylib libamrwb.so

.PHONY: clean
