import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var i18n: I18n
    @State private var glow = false
    @State private var rise = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            Circle()
                .fill(Theme.accent.opacity(0.16))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .scaleEffect(glow ? 1.15 : 0.85)

            VStack(spacing: 10) {
                Text("LabKit")
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundColor(Theme.text)

                Text(i18n.t("app_tagline"))
                    .font(.system(size: 13, weight: .medium))
                    .tracking(2.2)
                    .foregroundColor(Theme.accent)

                Rectangle()
                    .fill(Theme.line)
                    .frame(width: 120, height: 1)
                    .padding(.vertical, 14)

                Text(i18n.t("th_brand"))
                    .font(.system(size: 12, weight: .bold))
                    .tracking(3)
                    .foregroundColor(Theme.text.opacity(0.85))

                Text(i18n.t("th_tag"))
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.4)
                    .foregroundColor(Theme.dim)
            }
            .offset(y: rise ? 0 : 14)
            .opacity(rise ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) { glow = true }
            withAnimation(.easeOut(duration: 0.7)) { rise = true }
        }
    }
}

struct IntroView: View {
    @EnvironmentObject private var i18n: I18n
    @State private var page = 0
    let onFinish: () -> Void

    private let titles = ["intro_1_title", "intro_2_title", "intro_3_title", "intro_4_title"]
    private let bodies = ["intro_1_body", "intro_2_body", "intro_3_body", "intro_4_body"]

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if page < 3 {
                        Button(i18n.t("intro_skip")) { onFinish() }
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.dim)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .frame(height: 44)

                Spacer(minLength: 0)

                TabView(selection: $page) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 18) {
                            Text(["🧪", "🔬", "🌐", "🚀"][i])
                                .font(.system(size: 64))

                            Text(i18n.t(titles[i]))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Theme.text)
                                .multilineTextAlignment(.center)

                            Text(i18n.t(bodies[i]))
                                .font(.system(size: 14))
                                .foregroundColor(Theme.dim)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 8)

                            if i == 2 {
                                langRow
                                    .padding(.top, 6)
                            }
                        }
                        .padding(.horizontal, 26)
                        .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                Spacer(minLength: 0)

                HStack(spacing: 10) {
                    PillButton(title: i18n.t(page == 3 ? "intro_start" : "intro_next"),
                               action: advance)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 26)
            }
        }
    }

    private var langRow: some View {
        HStack(spacing: 8) {
            ForEach(I18n.all) { l in
                Button {
                    i18n.select(l.id)
                } label: {
                    Text(l.id.uppercased())
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(i18n.lang == l.id ? Color(hex: 0x061019) : Theme.dim)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(i18n.lang == l.id ? Theme.accent : Theme.card2)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func advance() {
        if page < 3 {
            withAnimation { page += 1 }
        } else {
            onFinish()
        }
    }
}
