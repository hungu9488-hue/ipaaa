import SwiftUI

// MARK: - Sensors

struct SensorsModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var motion = MotionHub()
    @StateObject private var baro = BaroHub()
    @State private var index = 0

    private let keys = ["s_accel", "s_grav", "s_gyro", "s_linear", "s_rot", "s_mag", "s_pressure"]

    private var vector: Vec3 {
        switch index {
        case 0: return motion.accel
        case 1: return motion.gravity
        case 2: return motion.gyro
        case 3: return motion.linear
        case 4: return motion.attitude
        case 5: return motion.magnetic
        default: return Vec3(x: baro.pressureHPa, y: baro.relativeAltitude, z: 0)
        }
    }

    private var unitLabel: String {
        switch index {
        case 0, 1, 3: return "m/s²"
        case 2: return "rad/s"
        case 4: return "°"
        case 5: return "µT"
        default: return "hPa"
        }
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_sensors"), tint: module.color) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(keys.indices, id: \.self) { i in
                        Button {
                            index = i
                        } label: {
                            Text(i18n.t(keys[i]))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(index == i ? Color(hex: 0x061019) : Theme.dim)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(index == i ? module.color : Theme.card2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            HStack(spacing: 10) {
                Readout(label: "X", value: Fmt.num(vector.x, 2), unit: unitLabel, tint: module.color)
                Readout(label: "Y", value: Fmt.num(vector.y, 2), unit: unitLabel, tint: Theme.blue)
                Readout(label: "Z", value: Fmt.num(vector.z, 2), unit: unitLabel, tint: Theme.pink)
            }

            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    Text("max")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(vector.magnitude, 2))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.text)
                        Text(unitLabel)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.dim)
                    }
                    AxisBars(vector: vector, tint: module.color)
                        .frame(height: 60)
                }
            }

            if index == 6 {
                Hint(text: i18n.t("ba_hint"))
            } else {
                Hint(text: i18n.t("s_hint"))
            }

            if !motion.running && index != 6 {
                EmptyNote(text: i18n.t("s_wait"))
            }

        }
        .onAppear {
            motion.start()
            baro.start()
        }
        .onDisappear {
            motion.stop()
            baro.stop()
        }
    }
}

struct AxisBars: View {
    let vector: Vec3
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            let maxV = max(1e-6, max(abs(vector.x), max(abs(vector.y), abs(vector.z))))
            let w = geo.size.width / 3
            HStack(alignment: .center, spacing: 0) {
                bar(value: vector.x, maxV: maxV, color: tint, height: geo.size.height)
                bar(value: vector.y, maxV: maxV, color: Theme.blue, height: geo.size.height)
                bar(value: vector.z, maxV: maxV, color: Theme.pink, height: geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
            .overlay(
                Rectangle().fill(Theme.line).frame(height: 1),
                alignment: .center
            )
            .frame(width: w * 3)
        }
    }

    private func bar(value: Double, maxV: Double, color: Color, height: CGFloat) -> some View {
        let ratio = CGFloat(min(1, abs(value) / maxV))
        let h = max(2, ratio * (height / 2))
        return VStack(spacing: 0) {
            if value >= 0 {
                Spacer(minLength: height / 2)
                RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 26, height: h)
                Spacer(minLength: 0)
            } else {
                Spacer(minLength: 0)
                RoundedRectangle(cornerRadius: 3).fill(color.opacity(0.75)).frame(width: 26, height: h)
                Spacer(minLength: height / 2)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Oscilloscope

struct ScopeModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var mic = MicHub()

    var body: some View {
        ToolScreen(title: i18n.t("m_scope"), tint: module.color) {
            Panel(pad: 10) {
                Canvas { context, size in
                    let mid = size.height / 2
                    var grid = Path()
                    var x: CGFloat = 0
                    while x <= size.width {
                        grid.move(to: CGPoint(x: x, y: 0))
                        grid.addLine(to: CGPoint(x: x, y: size.height))
                        x += size.width / 8
                    }
                    var y: CGFloat = 0
                    while y <= size.height {
                        grid.move(to: CGPoint(x: 0, y: y))
                        grid.addLine(to: CGPoint(x: size.width, y: y))
                        y += size.height / 6
                    }
                    context.stroke(grid, with: .color(Theme.line.opacity(0.6)), lineWidth: 0.5)

                    guard mic.wave.count > 1 else { return }
                    var path = Path()
                    let step = size.width / CGFloat(mic.wave.count - 1)
                    for (i, v) in mic.wave.enumerated() {
                        let amp = CGFloat(min(1, max(0, v))) * mid * 0.95
                        let px = CGFloat(i) * step
                        if i == 0 {
                            path.move(to: CGPoint(x: px, y: mid - amp))
                        } else {
                            path.addLine(to: CGPoint(x: px, y: mid - amp))
                        }
                    }
                    context.stroke(path, with: .color(module.color), lineWidth: 1.8)

                    var path2 = Path()
                    for (i, v) in mic.wave.enumerated() {
                        let amp = CGFloat(min(1, max(0, v))) * mid * 0.95
                        let px = CGFloat(i) * step
                        if i == 0 {
                            path2.move(to: CGPoint(x: px, y: mid + amp))
                        } else {
                            path2.addLine(to: CGPoint(x: px, y: mid + amp))
                        }
                    }
                    context.stroke(path2, with: .color(module.color.opacity(0.55)), lineWidth: 1.2)
                }
                .frame(height: 240)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.bg))
            }

            HStack(spacing: 10) {
                Readout(label: "dBFS", value: Fmt.num(mic.levelDB, 1), tint: module.color)
                Readout(label: "Peak", value: Fmt.num(mic.peakDB, 1), tint: Theme.amber)
            }
            Hint(text: i18n.t("d_scope"))

            if mic.denied {
                EmptyNote(text: i18n.t("so_perm"))
            }

            PillButton(title: i18n.t(mic.running ? "so_stop" : "so_start"),
                       tint: module.color,
                       filled: mic.running) {
                if mic.running { mic.stop() } else { mic.start() }
            }
        }
        .onDisappear { mic.stop() }
    }
}

// MARK: - Spectrum

struct SpectrumModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var mic = MicHub()
    @State private var frozen: [Float] = []

    private var bars: [Float] { frozen.isEmpty ? mic.spectrum : frozen }

    private var noteName: String {
        let hz = mic.dominantHz
        guard hz > 20 else { return "—" }
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let midi = 69 + 12 * log2(hz / 440)
        let rounded = Int(midi.rounded())
        let idx = ((rounded % 12) + 12) % 12
        let octave = rounded / 12 - 1
        return "\(names[idx])\(octave)"
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_spectrum"), tint: module.color) {
            Panel(pad: 10) {
                HStack(alignment: .bottom, spacing: 2) {
                    ForEach(bars.indices, id: \.self) { i in
                        Capsule()
                            .fill(
                                LinearGradient(colors: [module.color, module.color.opacity(0.25)],
                                               startPoint: .top, endPoint: .bottom)
                            )
                            .frame(height: max(2, CGFloat(bars[i]) * 200))
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 210, alignment: .bottom)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.bg))
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("sp_peak"), value: Fmt.num(mic.dominantHz, 0), unit: "Hz", tint: module.color)
                Readout(label: i18n.t("sp_note"), value: noteName, tint: Theme.pink)
            }

            Hint(text: i18n.t("sp_hint"))

            if mic.denied { EmptyNote(text: i18n.t("so_perm")) }

            HStack(spacing: 10) {
                PillButton(title: i18n.t(mic.running ? "sp_stop" : "sp_start"), tint: module.color) {
                    if mic.running { mic.stop() } else { mic.start() }
                }
                PillButton(title: i18n.t(frozen.isEmpty ? "sp_freeze" : "sp_unfreeze"),
                           tint: Theme.blue, filled: false) {
                    if frozen.isEmpty {
                        frozen = mic.spectrum
                    } else {
                        frozen = []
                    }
                }
            }
        }
        .onDisappear { mic.stop() }
    }
}

// MARK: - Clap timer

struct AcousticModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var mic = MicHub()
    @State private var threshold: Double = -22
    @State private var marks: [Date] = []
    @State private var listening = false
    @State private var lastMark = Date.distantPast

    private var intervals: [Double] {
        guard marks.count > 1 else { return [] }
        return zip(marks.dropFirst(), marks).map { $0.timeIntervalSince($1) }
    }

    private var average: Double {
        intervals.isEmpty ? 0 : intervals.reduce(0, +) / Double(intervals.count)
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_acoustic"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(i18n.t("ac_thr"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        Spacer()
                        Text("\(Int(threshold)) dBFS")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(module.color)
                    }
                    Slider(value: $threshold, in: -60 ... -5, step: 1)
                        .accentColor(module.color)

                    LevelMeter(level: mic.levelDB, threshold: threshold, tint: module.color)
                        .frame(height: 54)
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("ac_count"), value: "\(marks.count)", tint: module.color)
                Readout(label: i18n.t("ac_avg"), value: Fmt.num(average, 2), unit: "s", tint: Theme.amber)
            }

            if listening {
                Text(i18n.t("ac_listen"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.accent)
            } else {
                Hint(text: i18n.t("ac_hint"))
            }

            if mic.denied { EmptyNote(text: i18n.t("so_perm")) }

            PillButton(title: i18n.t(listening ? "so_stop" : "ac_wait"), tint: module.color) {
                if listening {
                    mic.stop()
                    listening = false
                } else {
                    marks = []
                    lastMark = .distantPast
                    mic.start()
                    listening = true
                }
            }
        }
        .onReceive(mic.$levelDB) { level in
            guard listening, level > threshold else { return }
            let now = Date()
            if now.timeIntervalSince(lastMark) > 0.12 {
                lastMark = now
                marks.append(now)
            }
        }
        .onDisappear {
            mic.stop()
            listening = false
        }
    }
}

struct LevelMeter: View {
    let level: Double
    let threshold: Double
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            let span = 60.0
            let norm = CGFloat(max(0, min(1, (level + span) / span)))
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8).fill(Theme.bg)
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(colors: [tint.opacity(0.5), tint],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: max(4, norm * geo.size.width))
                Rectangle()
                    .fill(Theme.amber)
                    .frame(width: 2)
                    .offset(x: CGFloat(max(0, min(1, (threshold + span) / span))) * geo.size.width)
            }
        }
    }
}
