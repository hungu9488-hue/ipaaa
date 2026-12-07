import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var i18n: I18n
    @State private var selected: LabModule?
    @State private var showLang = false
    @State private var showAbout = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    hero

                    ForEach(ModGroup.allCases, id: \.rawValue) { group in
                        SectionLabel(text: i18n.t(group.titleKey))
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Catalog.of(group)) { mod in
                                Button {
                                    selected = mod
                                } label: {
                                    ModuleCard(module: mod)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    footer
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
        }
        .fullScreenCover(item: $selected) { mod in
            ModuleRouter(module: mod)
                .environmentObject(i18n)
        }
        .sheet(isPresented: $showLang) {
            LanguageSheet()
                .environmentObject(i18n)
        }
        .sheet(isPresented: $showAbout) {
            AboutSheet()
                .environmentObject(i18n)
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(i18n.t("th_brand"))
                    .font(.system(size: 15, weight: .heavy))
                    .tracking(2.6)
                    .foregroundColor(Theme.text)
                Text(i18n.t("th_tag"))
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.8)
                    .foregroundColor(Theme.accent)
            }

            Spacer()

            Button {
                showLang = true
            } label: {
                Text(i18n.lang.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Theme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Theme.card2))
                    .overlay(Capsule().stroke(Theme.accent.opacity(0.35), lineWidth: 1))
            }
            .buttonStyle(.plain)

            Button {
                showAbout = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.dim)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Theme.card2))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(i18n.t("hero_title"))
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.accent)

            Text(i18n.t("hero_body"))
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Theme.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.card2, Theme.card],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.accent.opacity(0.25), lineWidth: 1)
        )
        .padding(.top, 4)
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("LabKit 2.0 · build 3")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.dim)
            Text("© 2026 Tấn Hưng")
                .font(.system(size: 11))
                .foregroundColor(Theme.dim.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 18)
    }
}

struct ModuleCard: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(module.emoji)
                .font(.system(size: 22))
                .frame(height: 28)

            Text(i18n.t(module.titleKey))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.text)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(i18n.t(module.descKey))
                .font(.system(size: 11))
                .foregroundColor(Theme.dim)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(module.color.opacity(0.35), lineWidth: 1)
        )
    }
}

struct LanguageSheet: View {
    @EnvironmentObject private var i18n: I18n
    @Environment(\.presentationMode) private var presentation

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 6) {
                Text(i18n.t("lang"))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Theme.text)
                    .padding(.bottom, 8)

                ForEach(I18n.all) { l in
                    Button {
                        i18n.select(l.id)
                        presentation.wrappedValue.dismiss()
                    } label: {
                        HStack {
                            Text(l.name)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Theme.text)
                            Spacer()
                            if i18n.lang == l.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Theme.accent)
                            }
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(i18n.lang == l.id ? Theme.card2 : Theme.card)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
            }
            .padding(18)
        }
    }
}

struct AboutSheet: View {
    @EnvironmentObject private var i18n: I18n
    @Environment(\.presentationMode) private var presentation

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("LabKit")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundColor(Theme.text)

                Text(i18n.t("about_title"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.accent)

                Text(i18n.t("about_body"))
                    .font(.system(size: 13))
                    .foregroundColor(Theme.dim)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                PillButton(title: i18n.t("about_ok")) {
                    presentation.wrappedValue.dismiss()
                }
                .padding(.top, 6)
            }
            .padding(24)
        }
    }
}
