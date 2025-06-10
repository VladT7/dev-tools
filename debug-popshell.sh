#!/bin/bash

# Debug script for Pop Shell workspace issues

echo "=== POP SHELL WORKSPACE DEBUG ==="
echo

# Check if Pop Shell is enabled
echo "1. Checking if Pop Shell is enabled:"
if gnome-extensions list --enabled | grep -q "pop-shell"; then
    echo "✓ Pop Shell is enabled"
else
    echo "✗ Pop Shell is NOT enabled"
    echo "Enable it with: gnome-extensions enable pop-shell@system76.com"
fi
echo

# Check workspace settings
echo "2. Current workspace settings:"
echo "Dynamic workspaces: $(gsettings get org.gnome.mutter dynamic-workspaces)"
echo "Number of workspaces: $(gsettings get org.gnome.desktop.wm.preferences num-workspaces)"
echo "Workspace only on primary: $(gsettings get org.gnome.mutter workspaces-only-on-primary)"
echo

# Check current workspaces via wmctrl
echo "3. Current workspaces (via wmctrl):"
wmctrl -d
echo

# Check current windows and their workspaces
echo "4. Current windows and their workspaces:"
wmctrl -l | while read -r line; do
    window_id=$(echo "$line" | awk '{print $1}')
    workspace=$(echo "$line" | awk '{print $2}')
    window_name=$(echo "$line" | cut -d' ' -f4-)
    echo "Window: $window_name -> Workspace: $workspace (ID: $window_id)"
done
echo

# Test moving a window
echo "5. Testing window movement:"
echo "Finding a window to test with..."
test_window=$(wmctrl -l | head -1 | awk '{print $1}')
if [ -n "$test_window" ]; then
    echo "Testing with window ID: $test_window"
    echo "Current workspace of test window: $(wmctrl -l | grep $test_window | awk '{print $2}')"
    
    echo "Attempting to move to workspace 1..."
    wmctrl -i -r "$test_window" -t 1
    sleep 2
    
    echo "New workspace of test window: $(wmctrl -l | grep $test_window | awk '{print $2}')"
    
    # Check if workspaces increased
    echo "Workspaces after move:"
    wmctrl -d
else
    echo "No windows found to test with"
fi
echo

# Check GNOME Shell version and extensions
echo "6. GNOME Shell and extensions info:"
echo "GNOME Shell version: $(gnome-shell --version)"
echo "Enabled extensions:"
gnome-extensions list --enabled
echo

# Check for Pop Shell specific settings
echo "7. Pop Shell specific settings:"
if gsettings list-schemas | grep -q "org.gnome.shell.extensions.pop-shell"; then
    echo "Pop Shell schema found, checking settings..."
    # These might not all exist, so we'll check each one
    for setting in active-hint edge-tiling fullscreen-launcher gap-inner gap-outer smart-gaps snap-to-grid tile-by-default; do
        if gsettings list-keys org.gnome.shell.extensions.pop-shell | grep -q "$setting"; then
            echo "$setting: $(gsettings get org.gnome.shell.extensions.pop-shell $setting 2>/dev/null || echo 'not found')"
        fi
    done
else
    echo "Pop Shell schema not found"
fi
echo

echo "=== DEBUG COMPLETE ==="
echo
echo "If workspaces aren't being created, try:"
echo "1. Disable dynamic workspaces: gsettings set org.gnome.mutter dynamic-workspaces false"
echo "2. Set fixed workspace count: gsettings set org.gnome.desktop.wm.preferences num-workspaces 10"
echo "3. Restart GNOME Shell: Alt+F2, type 'r', press Enter"
echo "4. Or restart Pop Shell: gnome-extensions disable pop-shell@system76.com && gnome-extensions enable pop-shell@system76.com"
