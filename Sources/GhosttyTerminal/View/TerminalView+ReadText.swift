//
//  TerminalView+ReadText.swift
//  libghostty-spm
//

#if canImport(UIKit)
    import UIKit

    public extension UITerminalView {
        /// Full terminal text — scrollback plus active screen — without
        /// touching the user's selection or the clipboard. Returns nil when
        /// no surface exists yet.
        func readFullText() -> String? {
            surface?.readFullText()
        }
    }
#else
    #if canImport(AppKit)
        import AppKit

        public extension AppTerminalView {
            /// Full terminal text — scrollback plus active screen — without
            /// touching the user's selection or the clipboard. Returns nil when
            /// no surface exists yet.
            func readFullText() -> String? {
                surface?.readFullText()
            }
        }
    #endif
#endif
