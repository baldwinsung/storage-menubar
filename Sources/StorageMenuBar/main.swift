// StorageMenuBar
// Created with assistance from Claude (https://claude.ai) by Anthropic.
// MIT License — see LICENSE file for details.

import Cocoa

// `--print`: one line "NN% level" and exit (used by CI and in Terminal).
if CommandLine.arguments.contains("--print") {
    guard let p = percentOverride() ?? Disk.startup()?.percent else { exit(1) }
    print("\(p)% \(Level(percent: p).rawValue)")
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
