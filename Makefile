# Builds libamrwb.dylib, the 3GPP AMR-WB codec loaded by amrwb.py (macOS).
# Usage: make          make clean

CC      = clang
# gnu89: the sources predate C99.
# -ffp-contract=off: no fused multiply-add, closer to the reference x86 results.
CFLAGS  = -O2 -std=gnu89 -ffp-contract=off -fno-strict-aliasing -w
BUILD   = build

SRC     = $(wildcard c-code/lib_amr/*.c c-code/common/*.c)
HEADERS = $(wildcard c-code/include/*.h c-code/lib_amr/*.h)

libamrwb.dylib: $(SRC:%.c=$(BUILD)/%.o)
	$(CC) -dynamiclib $^ -lm -o $@

$(BUILD)/%.o: %.c $(HEADERS)
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(BUILD) libamrwb.dylib

.PHONY: clean
