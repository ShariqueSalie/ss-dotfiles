#!/usr/bin/env bash

# Move nvim folder to .config
NVIM_DIR="$HOME/.config/nvim"
if [ -L $NVIM_DIR ]; then
    current_link_target=$(realpath -m "$NVIM_DIR")
    if [[ "$current_link_target" == *".mydotfiles"* ]]; then
        rm $NVIM_DIR
        echo "Symlink $NVIM_DIR removed"
        if [ -d $current_link_target ]; then
            cp -rf $current_link_target ~/.config
            if [ -d $NVIM_DIR ]; then
                rm -rf $current_link_target
            fi
            echo "$current_link_target moved to ~./config"
        fi
    fi
fi

# Remove matugen from .local/bin
if [ -f $HOME/.local/bin/matugen ]; then
    rm "$HOME/.local/bin/matugen"
    info "matugen removed from ~/.local/bin"
fi

# Remove default52.conf windowrule
if [ -f $HOME/.config/hypr/conf/windowrules/default52.conf ]; then
    rm "$HOME/.config/hypr/conf/windowrules/default52.conf"
    info "default52.conf windowrule removed."
fi

if [ -f $HOME/.config/sal1e/settings/wallpaper-effect.sh ]; then
    mv $HOME/.config/sal1e/settings/wallpaper-effect.sh $HOME/.config/sal1e/settings/wallpaper-effect
fi

if [ -f $HOME/.config/sal1e/settings/wallpaper-automation.sh ]; then
    mv $HOME/.config/sal1e/settings/wallpaper-automation.sh $HOME/.config/sal1e/settings/wallpaper-automation
fi

# Update an old default editor.sh that the user did not change. Old
# releases shipped only the line "gnome-text-editor" (or "mousepad"). That
# line drops the file names that callers such as "sal1e-dock edit" give.
# The update restores the old settings folder, so the new default editor.sh
# does not replace it.
sal1e_migrate_editor() {
    local editor_file="$HOME/.config/sal1e/settings/editor.sh"
    [ -f "$editor_file" ] || return 0
    local editor_cmd
    editor_cmd="$(< "$editor_file")"
    case "$editor_cmd" in
        gnome-text-editor | mousepad)
            # shellcheck disable=SC2016 # "$@" must stay literal in the new file
            printf '#!/bin/bash\n%s "$@"\n' "$editor_cmd" > "$editor_file"
            info "editor.sh updated: $editor_cmd now opens the given files"
            ;;
    esac
}
sal1e_migrate_editor
unset -f sal1e_migrate_editor

# Move away the nested settings folder that old installer versions made.
# Before the installer used "cp -aT", each update copied the settings folder
# into itself as settings/settings. No script reads that copy. The move keeps
# it in ~/.cache/sal1e, so the user can still get files back from it.
sal1e_migrate_nested_settings() {
    local nested_dir="$HOME/.config/sal1e/settings/settings"
    [ -d "$nested_dir" ] && [ ! -L "$nested_dir" ] || return 0
    local target_dir
    target_dir="$HOME/.cache/sal1e/nested-settings-$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$HOME/.cache/sal1e"
    if mv -- "$nested_dir" "$target_dir"; then
        info "Nested folder $nested_dir moved to $target_dir"
    fi
}
sal1e_migrate_nested_settings
unset -f sal1e_migrate_nested_settings
