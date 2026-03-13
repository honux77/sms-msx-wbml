SJASMPLUS ?= sjasmplus
BUILD_DIR := build
ROM := $(BUILD_DIR)/wbml-msx2p.rom

.PHONY: all clean run

all: $(ROM)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(ROM): src/main.asm | $(BUILD_DIR)
	$(SJASMPLUS) --raw=$(ROM) --lst=$(BUILD_DIR)/main.lst --sym=$(BUILD_DIR)/main.sym $<

clean:
	rm -rf $(BUILD_DIR)

run: $(ROM)
	openmsx -machine Philips_NMS_8250 -cart $(ROM)
