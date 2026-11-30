# Variables
BIN_DIR = $(HOME)/.local/bin
LIB_DIR = $(HOME)/.local/share/sal1e-dotfiles-installer

.PHONY: install uninstall test

install:
	@echo "Installing sal1e-dotfiles-installer..."
	mkdir -p $(BIN_DIR)
	mkdir -p $(LIB_DIR)

	@echo "Installing binary..."
	install -m 755 bin/sal1e-dotfiles-installer $(BIN_DIR)/

	@echo "Installing libraries..."
	install -m 644 lib/*.sh $(LIB_DIR)/
	@echo "Done! Make sure $(BIN_DIR) is in your PATH."

uninstall:
	rm -f $(BIN_DIR)/sal1e-dotfiles-installer
	rm -rf $(LIB_DIR)
	@echo "Removed sal1e-dotfiles-installer."

test:
	bats tests/