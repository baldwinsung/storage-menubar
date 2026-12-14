// StorageMenuBar
// Created with assistance from Claude (https://claude.ai) by Anthropic.
// MIT License — see LICENSE file for details.

import Foundation

enum Level: String {
    case green, yellow, red, siren

    init(percent: Int) {
        switch percent {
        case 95...: self = .siren
        case 90...: self = .red
        case 80...: self = .yellow
        default: self = .green
        }
    }
}

struct Disk {
    let total: Int64
    let free: Int64
    /// Part of `free` that macOS still has to reclaim (caches, local snapshots).
    var purgeable: Int64 = 0

    var used: Int64 { total - free }
    /// Rounded down, so the number shown always agrees with the colour.
    var percent: Int { total > 0 ? Int(used * 100 / total) : 0 }

    /// The startup disk. "Available for important usage" counts purgeable
    /// space as free, which is what Finder and System Settings show.
    static func startup() -> Disk? {
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey, .volumeAvailableCapacityKey]
        guard let v = try? URL(fileURLWithPath: "/").resourceValues(forKeys: keys),
              let total = v.volumeTotalCapacity,
              let free = v.volumeAvailableCapacityForImportantUsage else { return nil }
        let raw = v.volumeAvailableCapacity.map(Int64.init) ?? free
        return Disk(total: Int64(total), free: free, purgeable: max(free - raw, 0))
    }

    /// Plain text for Copy Summary. No computer name, user name or serial.
    func summary(percent shown: Int, app: String, os: String) -> String {
        """
        StorageMenuBar \(app) · macOS \(os)
        Startup disk: \(shown)% used (\(Level(percent: shown).rawValue))
        Used: \(Disk.format(used)) of \(Disk.format(total))
        Free: \(Disk.format(free)) (purgeable: \(Disk.format(purgeable)))
        """
    }

    static func format(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

/// `--percent N` overrides the reading, to see what each state looks like.
func percentOverride() -> Int? {
    let a = CommandLine.arguments
    guard let i = a.firstIndex(of: "--percent"), i + 1 < a.count, let n = Int(a[i + 1]) else { return nil }
    return min(max(n, 0), 100)
}
