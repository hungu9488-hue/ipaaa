import SwiftUI

enum Theme {
    static let bg     = Color(hex: 0x070B16)
    static let card   = Color(hex: 0x0F1726)
    static let card2  = Color(hex: 0x141F33)
    static let line   = Color(hex: 0x1E2B45)
    static let text   = Color(hex: 0xE8EEF9)
    static let dim    = Color(hex: 0x8A9BB8)
    static let accent = Color(hex: 0x2FE3C4)
    static let violet = Color(hex: 0x7B6CFE)
    static let blue   = Color(hex: 0x4FA8FE)
    static let amber  = Color(hex: 0xFFC856)
    static let green  = Color(hex: 0x6BE079)
    static let pink   = Color(hex: 0xFF7AC7)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

/// Dark rounded card used all over the app.
struct Panel<Content: View>: View {
    var pad: CGFloat
    var content: () -> Content

    init(pad: CGFloat = 16, @ViewBuilder content: @escaping () -> Content) {
        self.pad = pad
        self.content = content
    }

    var body: some View {
        content()
            .padding(pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.line, lineWidth: 1)
            )
    }
}

/// Big number + caption, e.g. "62.4  µT".
struct Readout: View {
    let label: String
    let value: String
    var unit: String = ""
    var tint: Color = Theme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.dim)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(tint)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.card2))
    }
}

struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold))
            .tracking(1.4)
            .foregroundColor(Theme.dim)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
    }
}

struct PillButton: View {
    let title: String
    var tint: Color = Theme.accent
    var filled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(filled ? Color(hex: 0x061019) : tint)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(filled ? tint : Theme.card2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(filled ? Color.clear : tint.opacity(0.55), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct Hint: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(Theme.dim)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Common chrome for every tool screen: back chevron, title, scrollable content.
struct ToolScreen<Content: View>: View {
    let title: String
    let tint: Color
    let content: () -> Content

    @Environment(\.presentationMode) private var presentation

    init(title: String, tint: Color, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.tint = tint
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    presentation.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(tint)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Theme.card2))
                }
                .buttonStyle(.plain)

                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.text)
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            ScrollView {
                VStack(spacing: 14) {
                    content()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
                .padding(.top, 4)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}

struct EmptyNote: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(Theme.dim)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 24)
    }
}
