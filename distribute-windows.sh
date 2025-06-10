#!/bin/bash

# Setup script for window distribution

SCRIPT_NAME="distribute-windows.sh"
INSTALL_DIR="$HOME/.local/bin"
DESKTOP_FILE="$HOME/.local/share/applications/window-distributor.desktop"

# Create installation directory if it doesn't exist
mkdir -p "$INSTALL_DIR"

# Check if wmctrl is installed
if ! command -v wmctrl &> /dev/null; then
    echo "Installing wmctrl..."
    sudo apt update
    sudo apt install -y wmctrl
fi

# Check if xdotool is installed (needed for Pop Shell untiling)
if ! command -v xdotool &> /dev/null; then
    echo "Installing xdotool (needed for Pop Shell integration)..."
    sudo apt install -y xdotool
fi

# Copy the main script
if [ -f "$SCRIPT_NAME" ]; then
    cp "$SCRIPT_NAME" "$INSTALL_DIR/"
    chmod +x "$INSTALL_DIR/$SCRIPT_NAME"
    echo "Script installed to $INSTALL_DIR/$SCRIPT_NAME"
else
    echo "Error: $SCRIPT_NAME not found in current directory"
    exit 1
fi

# Add to PATH if not already there
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo "Adding $INSTALL_DIR to PATH..."
    # Detect shell and add to appropriate rc file
    if [[ -n "$ZSH_VERSION" ]] || [[ "$SHELL" == *"zsh"* ]]; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
        echo "Please run 'source ~/.zshrc' or restart your terminal"
    else
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
        echo "Please run 'source ~/.bashrc' or restart your terminal"
    fi
fi

# Create desktop file for easy access
cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Name=Window Distributor
Comment=Distribute windows across workspaces
Exec=$INSTALL_DIR/$SCRIPT_NAME auto
Icon=preferences-system-windows
Terminal=false
Type=Application
Categories=Utility;
EOF

echo "Desktop file created at $DESKTOP_FILE"

# Create keyboard shortcuts setup instructions
cat << EOF

=== SETUP COMPLETE ===

The window distribution script has been installed. Here's how to use it:

1. Manual usage:
   - distribute-windows.sh auto    (auto-detect setup)
   - distribute-windows.sh work    (work setup)
   - distribute-windows.sh home    (home setup)
   - distribute-windows.sh raw     (laptop only)
   - distribute-windows.sh monitor (auto-monitor changes)

2. Set up keyboard shortcuts (recommended):
   Go to Settings > Keyboard > Keyboard Shortcuts > Custom Shortcuts
   
   Add these shortcuts:
   - Name: "Distribute Windows"
     Command: $INSTALL_DIR/$SCRIPT_NAME auto
     Shortcut: Super+D (or your preference)
   
   - Name: "Monitor Display Changes"
     Command: gnome-terminal -- $INSTALL_DIR/$SCRIPT_NAME monitor
     Shortcut: Super+Shift+D (or your preference)

3. Auto-start monitoring (optional):
   To automatically monitor display changes on login, add this to your startup applications:
   Command: $INSTALL_DIR/$SCRIPT_NAME monitor

4. Dock integration:
   The desktop file has been created, so you can find "Window Distributor" in your applications menu.

=== CUSTOMIZATION ===

To customize which apps go to which workspaces, edit the APP_WORKSPACES array in:
$INSTALL_DIR/$SCRIPT_NAME

Current mapping:
1. Chrome
2. Terminal (Wezterm)
3. VS Code
4. DBeaver
5. GitHub Desktop
6. Sublime Text
7. Postman
8. Slack
9. Spotify
10. Other apps

EOF
