SHELL := /bin/bash

.PHONY: all install homebrew timezone tools optional link vim-plugins tmux-plugins karabiner ghostty clean help

help:
	@echo "make all           - alias for 'make install'"
	@echo "make install       - full setup: homebrew (macOS) + timezone + required tools + optional tools + link + vim/tmux plugins"
	@echo "make homebrew      - install Homebrew via the official installer (macOS only)"
	@echo "make timezone      - set system timezone to Asia/Singapore"
	@echo "make tools         - install missing required tools (vim curl) plus upstream fzf/rg/bat/delta + source-built tmux into ~/.local"
	@echo "make optional      - install missing optional tools (git make docker python3 unzip) + upstream Go/bun + nvm with node 24 (npm included) + tldr via pipx + Karabiner-Elements and Ghostty on macOS"
	@echo "make link          - symlink .tmux.conf/.vimrc/.config/karabiner/.config/ghostty into \$$HOME and source bash|zsh/.workrc from ~/.bashrc|~/.zshrc"
	@echo "make vim-plugins   - install vim-plug and the plugins declared in vim/.vimrc"
	@echo "make tmux-plugins  - install TPM and tmux plugins"
	@echo "make karabiner     - install Karabiner-Elements via Homebrew cask (macOS only)"
	@echo "make ghostty       - install Ghostty via Homebrew cask (macOS only)"
	@echo "make clean         - remove symlinks, TPM, vim-plug, and the bashrc source block"

all: install

install:
	@./install.sh all

homebrew:
	@./install.sh homebrew

timezone:
	@./install.sh timezone

tools:
	@./install.sh tools

optional:
	@./install.sh optional

link:
	@./install.sh link

vim-plugins:
	@./install.sh vim-plugins

tmux-plugins:
	@./install.sh tmux-plugins

karabiner:
	@./install.sh karabiner

ghostty:
	@./install.sh ghostty

clean:
	@for f in $$HOME/.tmux.conf $$HOME/.vimrc $$HOME/.config/karabiner $$HOME/.config/ghostty; do \
	  if [ -L "$$f" ]; then echo "removing symlink $$f"; rm -f "$$f"; fi; \
	done
	@if [ -d "$$HOME/.tmux/plugins/tpm" ]; then \
	  echo "removing $$HOME/.tmux/plugins"; \
	  rm -rf "$$HOME/.tmux/plugins"; \
	fi
	@if [ -f "$$HOME/.vim/autoload/plug.vim" ]; then \
	  echo "removing $$HOME/.vim/autoload/plug.vim"; \
	  rm -f "$$HOME/.vim/autoload/plug.vim"; \
	fi
	@if [ -d "$$HOME/.vim/plugged" ]; then \
	  echo "removing $$HOME/.vim/plugged"; \
	  rm -rf "$$HOME/.vim/plugged"; \
	fi
	@for rc in $$HOME/.profile $$HOME/.bashrc $$HOME/.zshrc $$HOME/.config/fish/config.fish; do \
	  [ -f "$$rc" ] || continue; \
	  removed=0; \
	  for sh in bash zsh; do \
	    if grep -Fq "# >>> dotfiles: source $$sh/.workrc >>>" "$$rc"; then \
	      echo "removing $$sh/.workrc source block from $$rc"; \
	      sed -i.bak "/# >>> dotfiles: source $$sh\/\.workrc >>>/,/# <<< dotfiles: source $$sh\/\.workrc <<</d" "$$rc"; \
	      removed=1; \
	    fi; \
	  done; \
	  if grep -Fq "# >>> dotfiles: PATH additions >>>" "$$rc"; then \
	    echo "removing PATH additions block from $$rc"; \
	    sed -i.bak '/# >>> dotfiles: PATH additions >>>/,/# <<< dotfiles: PATH additions <<</d' "$$rc"; \
	    removed=1; \
	  fi; \
	  if grep -Fq "# >>> dotfiles: nvm init >>>" "$$rc"; then \
	    echo "removing nvm init block from $$rc"; \
	    sed -i.bak '/# >>> dotfiles: nvm init >>>/,/# <<< dotfiles: nvm init <<</d' "$$rc"; \
	    removed=1; \
	  fi; \
	  if grep -Fq "# >>> dotfiles: fzf init >>>" "$$rc"; then \
	    echo "removing fzf init block from $$rc"; \
	    sed -i.bak '/# >>> dotfiles: fzf init >>>/,/# <<< dotfiles: fzf init <<</d' "$$rc"; \
	    removed=1; \
	  fi; \
	  [ "$$removed" = "1" ] && rm -f "$$rc.bak"; \
	done; \
	exit 0
