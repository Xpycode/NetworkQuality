import SwiftUI

private struct SplitViewAutosaveHelper: NSViewRepresentable {
    let autosaveName: String

    func makeNSView(context: Context) -> AutosaveView {
        let view = AutosaveView()
        view.autosaveName = autosaveName
        return view
    }

    func updateNSView(_ nsView: AutosaveView, context: Context) {
        nsView.autosaveName = autosaveName
        nsView.configureEnclosingSplitView()
    }

    final class AutosaveView: NSView {
        var autosaveName = ""

        override func viewDidMoveToSuperview() {
            super.viewDidMoveToSuperview()
            configureEnclosingSplitView()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            configureEnclosingSplitView()
        }

        func configureEnclosingSplitView() {
            // SwiftUI can attach the hosting ancestors after this view itself.
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                var parent = self.superview
                while let ancestor = parent {
                    if let splitView = ancestor as? NSSplitView {
                        if splitView.autosaveName != self.autosaveName {
                            splitView.autosaveName = self.autosaveName
                        }
                        return
                    }
                    parent = ancestor.superview
                }
            }
        }
    }
}

extension View {
    /// Enables divider-position autosave for an enclosing `HSplitView` / `VSplitView`.
    /// Walks up the NSView hierarchy to find the parent `NSSplitView` and sets its
    /// `autosaveName`. Apply to a pane inside the split, not the split itself,
    /// and pair with a unique name per split view.
    func autosaveSplitView(named name: String) -> some View {
        self.background(SplitViewAutosaveHelper(autosaveName: name))
    }
}
