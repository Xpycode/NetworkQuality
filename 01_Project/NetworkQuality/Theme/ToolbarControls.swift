import SwiftUI

/// Main-window toolbar styling, separate from the in-content controls.
struct CompactToolbarButtonStyle: ButtonStyle {
    var isOn = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .medium))
            .frame(width: 32, height: 28)
            .foregroundStyle(isEnabled ? Color.primary : Color.secondary.opacity(0.5))
            .background(Color.primary.opacity(configuration.isPressed ? 0.20 : (isOn ? 0.12 : 0.04)))
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Color.primary.opacity(0.10)))
            .contentShape(Rectangle())
    }
}

struct ToolbarSpeedUnitSelector: View {
    @Binding var selection: String

    var body: some View {
        HStack(spacing: 2) {
            ForEach(SpeedUnit.allCases, id: \.rawValue) { unit in
                Button {
                    selection = unit.rawValue
                } label: {
                    Text(unit.rawValue)
                        .font(.system(size: 12, weight: selection == unit.rawValue ? .semibold : .medium))
                        .frame(width: 55, height: 24)
                        .foregroundStyle(selection == unit.rawValue ? Color.primary : Color.secondary)
                        .background(Color.primary.opacity(selection == unit.rawValue ? 0.16 : 0))
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == unit.rawValue ? .isSelected : [])
                .help(unit == .mbps ? "Display speed in megabits per second" : "Display speed in megabytes per second")
            }
        }
        .padding(2)
        .background(Color.primary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Color.primary.opacity(0.10)))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Bandwidth display unit")
    }
}

extension ToolbarContent {
    /// Avoid the system capsule around controls that draw their own borders.
    @ToolbarContentBuilder
    func compactToolbarBackground() -> some ToolbarContent {
        if #available(macOS 26.0, *) {
            self.sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}

// MARK: - Split views below the toolbar

extension View {
    /// Keeps an `HSplitView` below the window toolbar.
    ///
    /// The AppKit split view behind `HSplitView` stretches into the top safe area
    /// of this hidden-title-bar window (its frame starts at the window's top edge),
    /// so the first rows of each pane sit behind the toolbar (LAN Speed, Route Map).
    /// A view only extends into a safe area it touches; a hairline spacer above the
    /// split view stops it touching the top edge, so it stays below the toolbar.
    func splitViewBelowToolbar() -> some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 1)
                .accessibilityHidden(true)
            self
        }
    }
}
