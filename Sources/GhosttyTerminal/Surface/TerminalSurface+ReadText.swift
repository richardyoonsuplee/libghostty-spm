//
//  TerminalSurface+ReadText.swift
//  libghostty-spm
//

import Foundation
import GhosttyKit

public extension TerminalSurface {
    /// Reads the terminal's full text content — scrollback history plus the
    /// active screen — as plain text, independent of the user's selection.
    ///
    /// Uses `ghostty_surface_read_text` over a `GHOSTTY_POINT_SCREEN`
    /// selection spanning top-left to bottom-right, so hosts can scrape
    /// output (logs, fenced blocks) without touching the user's selection
    /// or the clipboard.
    func readFullText() -> String? {
        guard let s = rawValue else {
            TerminalDebugLog.log(.input, "surface readFullText ignored: missing surface")
            return nil
        }
        let selection = ghostty_selection_s(
            top_left: ghostty_point_s(
                tag: GHOSTTY_POINT_SCREEN,
                coord: GHOSTTY_POINT_COORD_TOP_LEFT,
                x: 0,
                y: 0
            ),
            bottom_right: ghostty_point_s(
                tag: GHOSTTY_POINT_SCREEN,
                coord: GHOSTTY_POINT_COORD_BOTTOM_RIGHT,
                x: 0,
                y: 0
            ),
            rectangle: false
        )
        var out = ghostty_text_s()
        guard ghostty_surface_read_text(s, selection, &out) else {
            TerminalDebugLog.log(.input, "surface readFullText returned false")
            return nil
        }
        defer { ghostty_surface_free_text(s, &out) }

        guard let textPtr = out.text, out.text_len > 0 else {
            TerminalDebugLog.log(.input, "surface readFullText empty")
            return ""
        }
        let bytes = UnsafeBufferPointer(start: textPtr, count: Int(out.text_len))
            .map { UInt8(bitPattern: $0) }
        let text = String(decoding: bytes, as: UTF8.self)
        TerminalDebugLog.log(
            .input,
            "surface readFullText bytes=\(text.utf8.count) lines=\(TerminalInputText.lineCount(in: text))"
        )
        return text
    }
}
