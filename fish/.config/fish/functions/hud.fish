function hud --description 'Steel Quickshell HUD: toggle (default), show, or hide'
    set -l action toggle
    test (count $argv) -gt 0; and set action $argv[1]
    quickshell ipc call hud $action
end
