import SwiftUI
import UIKit

// MARK: - Compass

struct CompassModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var heading = HeadingHub()
    @StateObject private var motion = MotionHub()

    private var direction: String {
        let h = heading.trueHeading
        let names = ["cp_n", "cp_ne", "cp_e", "cp_se", "cp_s", "cp_sw", "cp_w", "cp_nw"]
        let idx = Int((h + 22.5) / 45) % 8
        return i18n.t(names[idx])
    }

    private var level: Bool {
        abs(motion.attitude.x) < 2.5 && abs(motion.attitude.y) < 2.5
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_compass"), tint: module.color) {
            if !heading.available {
                EmptyNote(text: i18n.t("cp_need"))
            }

            Panel(pad: 12) {
                ZStack {
                    Canvas { context, size in
                        let center = CGPoint(x: size.width / 2, y: size.height / 2)
                        let radius = min(size.width, size.height) / 2 - 8

                        context.stroke(
                            Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                                   width: radius * 2, height: radius * 2)),
                            with: .color(Theme.line), lineWidth: 2
                        )

                        for i in 0..<72 {
                            let angle = Double(i) * 5 * Double.pi / 180 - Double.pi / 2
                            let long = i % 9 == 0
                            let r1 = radius - (long ? 16 : 8)
                            let p1 = CGPoint(x: center.x + CGFloat(cos(angle)) * r1,
                                             y: center.y + CGFloat(sin(angle)) * r1)
                            let p2 = CGPoint(x: center.x + CGFloat(cos(angle)) * radius,
                                             y: center.y + CGFloat(sin(angle)) * radius)
                            var tick = Path()
                            tick.move(to: p1)
                            tick.addLine(to: p2)
                            context.stroke(tick, with: .color(long ? Theme.text.opacity(0.7) : Theme.line),
                                           lineWidth: long ? 1.6 : 1)
                        }

                        // needle rotates with the heading
                        let rad = -heading.trueHeading * Double.pi / 180
                        let tip = CGPoint(x: center.x + CGFloat(sin(rad)) * (radius - 34),
                                          y: center.y - CGFloat(cos(rad)) * (radius - 34))
                        let tail = CGPoint(x: center.x - CGFloat(sin(rad)) * (radius - 34),
                                           y: center.y + CGFloat(cos(rad)) * (radius - 34))
                        var needle = Path()
                        needle.move(to: tip)
                        needle.addLine(to: CGPoint(x: center.x + CGFloat(cos(rad)) * 10,
                                                   y: center.y + CGFloat(sin(rad)) * 10))
                        needle.addLine(to: tail)
                        needle.addLine(to: CGPoint(x: center.x - CGFloat(cos(rad)) * 10,
                                                   y: center.y - CGFloat(sin(rad)) * 10))
                        needle.closeSubpath()
                        context.fill(needle, with: .color(module.color))

                        var north = Path()
                        north.move(to: tip)
                        north.addLine(to: center)
                        context.stroke(north, with: .color(module.color.opacity(0.18)), lineWidth: 26)
                    }

                    VStack(spacing: 2) {
                        Text("\(Int(heading.trueHeading.rounded()))°")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.text)
                            .monospacedDigit()
                        Text(direction)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(module.color)
                    }
                }
                .frame(height: 300)
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("cp_heading"), value: i18n.t(level ? "cp_flat" : "cp_level"),
                        tint: level ? Theme.green : Theme.amber)
                Readout(label: i18n.t("cp_level"), value: Fmt.num(heading.accuracy, 0), unit: "°", tint: Theme.blue)
            }
        }
        .onAppear {
            heading.start()
            motion.start(20)
        }
        .onDisappear {
            heading.stop()
            motion.stop()
        }
    }
}

// MARK: - Tone generator

struct ToneModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var tone = TonePlayer()
    @State private var position: Double = 0.55
    @State private var volume: Double = 0.4
    @State private var sweeping = false
    @State private var sweepTimer = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var frequency: Double {
        // 20 Hz … 8 kHz, logarithmic
        let low = 20.0
        let high = 8000.0
        return low * pow(high / low, position)
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_tone"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hz")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(tone.frequency, 0))
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundColor(module.color)
                            .monospacedDigit()
                        Text("Hz")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.dim)
                    }
                    Slider(value: $position, in: 0 ... 1)
                        .accentColor(module.color)
                    .onChange(of: position) { _ in
                        if tone.playing { tone.play(frequency) }
                    }
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("tn_lambda"), value: Fmt.num(tone.wavelength(), 3), unit: "m", tint: Theme.blue)
                Readout(label: i18n.t("tn_vol"), value: "\(Int(volume * 100))%", tint: Theme.amber)
            }

            Panel {
                VStack(alignment: .leading, spacing: 6) {
                    Text(i18n.t("tn_vol"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    Slider(value: $volume, in: 0 ... 1)
                        .accentColor(module.color)
                        .onChange(of: volume) { v in
                            tone.setVolume(v)
                        }
                }
            }

            Hint(text: i18n.t("tn_hint"))

            HStack(spacing: 10) {
                PillButton(title: i18n.t(tone.playing ? "so_stop" : "tn_play"), tint: module.color) {
                    if tone.playing {
                        tone.stop()
                    } else {
                        tone.start()
                        tone.play(frequency)
                    }
                }
                PillButton(title: i18n.t("tn_sweep"), tint: Theme.blue, filled: false) {
                    sweeping = true
                    tone.setVolume(volume)
                }
            }
        }
        .onDisappear { tone.stop() }
        .onReceive(sweepTimer) { _ in
            guard sweeping, tone.playing else { return }
            position += 0.01
            if position >= 1 {
                position = 1
                sweeping = false
            }
            tone.play(frequency)
        }
    }
}

// MARK: - Sound recorder

struct SoundModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var recorder = SoundRecorder()

    private var levelNorm: Double {
        max(0, min(1, (recorder.level + 60) / 60))
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_sound"), tint: module.color) {
            Panel {
                VStack(spacing: 14) {
                    Text(Fmt.duration(recorder.recording ? recorder.duration : recorder.position))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundColor(recorder.recording ? Theme.pink : module.color)
                        .monospacedDigit()

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.bg)
                            Capsule()
                                .fill(recorder.recording ? Theme.pink : module.color)
                                .frame(width: max(6, levelNorm * geo.size.width))
                        }
                    }
                    .frame(height: 14)

                    HStack(spacing: 10) {
                        PillButton(title: i18n.t(recorder.recording ? "so_stop" : "so_start"),
                                   tint: recorder.recording ? Theme.pink : module.color) {
                            recorder.toggleRecord()
                        }
                        PillButton(title: i18n.t("tn_play"), tint: Theme.blue, filled: false) {
                            recorder.play()
                        }
                    }
                }
            }

            if recorder.denied {
                EmptyNote(text: i18n.t("so_perm"))
            }

            if recorder.hasFile, let url = recorder.fileURL {
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(url.lastPathComponent)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(Theme.dim)
                        Text("\(Fmt.num(recorder.duration, 2)) s")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.text)
                    }
                }
            }

            Hint(text: i18n.t("d_sound"))
        }
        .onDisappear {
            if recorder.recording { recorder.stopRecord() }
        }
    }
}

// MARK: - Data log

struct DataModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var points: [CGPoint] = []
    @State private var inputX = ""
    @State private var inputY = ""
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    private var fit: (a: Double, b: Double, r2: Double)? {
        guard points.count >= 2 else { return nil }
        let n = Double(points.count)
        let sx = points.reduce(0) { $0 + Double($1.x) }
        let sy = points.reduce(0) { $0 + Double($1.y) }
        let sxx = points.reduce(0) { $0 + Double($1.x * $1.x) }
        let sxy = points.reduce(0) { $0 + Double($1.x * $1.y) }
        let denom = n * sxx - sx * sx
        guard denom != 0 else { return nil }
        let a = (n * sxy - sx * sy) / denom
        let b = (sy - a * sx) / n

        let meanY = sy / n
        var ssTot = 0.0
        var ssRes = 0.0
        for p in points {
            let predicted = a * Double(p.x) + b
            ssTot += pow(Double(p.y) - meanY, 2)
            ssRes += pow(Double(p.y) - predicted, 2)
        }
        let r2 = ssTot == 0 ? 1 : 1 - ssRes / ssTot
        return (a, b, r2)
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_data"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(pointsLabel)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)

                    Canvas { context, size in
                        drawPoints(context, size)
                    }
                    .frame(height: 220)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.bg))
                }
            }

            Panel {
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        field(i18n.t("d_x"), text: $inputX)
                        field(i18n.t("d_y"), text: $inputY)
                    }
                    HStack(spacing: 10) {
                        PillButton(title: i18n.t("d_add"), tint: module.color) { addPoint() }
                        PillButton(title: i18n.t("d_clear"), tint: Theme.pink, filled: false) {
                            points = []
                        }
                    }
                }
            }

            if let f = fit {
                HStack(spacing: 10) {
                    Readout(label: i18n.t("d_slope"), value: Fmt.num(f.a, 4), tint: module.color)
                    Readout(label: i18n.t("d_intercept"), value: Fmt.num(f.b, 4), tint: Theme.blue)
                }
                Readout(label: i18n.t("d_r2"), value: Fmt.num(f.r2, 4),
                        tint: f.r2 > 0.95 ? Theme.green : Theme.amber)
            } else {
                EmptyNote(text: points.isEmpty ? i18n.t("d_empty") : i18n.t("d_need"))
            }

            PillButton(title: i18n.t("d_export"), tint: Theme.blue, filled: false) {
                exportCSV()
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(items: shareItems)
            }
        }
    }

    private var pointsLabel: String {
        i18n.t("d_points").replacingOccurrences(of: "%1$d", with: "\(points.count)")
    }

    private func field(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.dim)
            TextField("0", text: text)
                .keyboardType(.numbersAndPunctuation)
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(Theme.text)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.bg))
        }
    }

    private func addPoint() {
        guard let x = Double(inputX.replacingOccurrences(of: ",", with: ".")),
              let y = Double(inputY.replacingOccurrences(of: ",", with: ".")) else { return }
        points.append(CGPoint(x: x, y: y))
        inputX = ""
        inputY = ""
    }

    private func drawPoints(_ context: GraphicsContext, _ size: CGSize) {
        guard !points.isEmpty else { return }
        let xs = points.map { Double($0.x) }
        let ys = points.map { Double($0.y) }
        let minX = xs.min() ?? 0
        let maxX = xs.max() ?? 1
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 1
        let spanX = max(0.0001, maxX - minX)
        let spanY = max(0.0001, maxY - minY)
        let pad: CGFloat = 22

        func px(_ x: Double) -> CGFloat {
            pad + CGFloat((x - minX) / spanX) * (size.width - pad * 2)
        }
        func py(_ y: Double) -> CGFloat {
            size.height - pad - CGFloat((y - minY) / spanY) * (size.height - pad * 2)
        }

        if let f = fit {
            var line = Path()
            line.move(to: CGPoint(x: px(minX), y: py(f.a * minX + f.b)))
            line.addLine(to: CGPoint(x: px(maxX), y: py(f.a * maxX + f.b)))
            context.stroke(line, with: .color(module.color), lineWidth: 2)
        }

        for p in points {
            let rect = CGRect(x: px(Double(p.x)) - 4, y: py(Double(p.y)) - 4, width: 8, height: 8)
            context.fill(Path(ellipseIn: rect), with: .color(Theme.blue))
        }
    }

    private func exportCSV() {
        var csv = "x,y\n"
        for p in points {
            csv += "\(p.x),\(p.y)\n"
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("labkit-data.csv")
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            shareItems = [url]
            showShare = true
        } catch {
            shareItems = [csv]
            showShare = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

// MARK: - Unit converter

struct UnitsModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var categoryIndex = 0
    @State private var value = "1"
    @State private var fromIndex = 0

    private var category: UnitCategory { Units.all[categoryIndex] }

    private var number: Double {
        Double(value.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_units"), tint: module.color) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Units.all.indices, id: \.self) { i in
                        Button {
                            categoryIndex = i
                            fromIndex = 0
                        } label: {
                            Text(i18n.t(Units.all[i].key))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(categoryIndex == i ? Color(hex: 0x061019) : Theme.dim)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(categoryIndex == i ? module.color : Theme.card2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(i18n.t("un_input"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    TextField("1", text: $value)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(module.color)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.bg))
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(category.units.indices, id: \.self) { i in
                        Button {
                            fromIndex = i
                        } label: {
                            Text(category.units[i].name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(fromIndex == i ? Color(hex: 0x061019) : Theme.dim)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(fromIndex == i ? Theme.blue : Theme.card2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            Panel {
                VStack(spacing: 0) {
                    ForEach(category.units.indices, id: \.self) { i in
                        let unit = category.units[i]
                        let converted = Units.convert(number,
                                                      from: category.units[fromIndex],
                                                      to: unit,
                                                      category: category.key)
                        HStack {
                            Text(unit.name)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(i == fromIndex ? module.color : Theme.dim)
                            Spacer()
                            Text(format(converted))
                                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                                .foregroundColor(Theme.text)
                        }
                        .padding(.vertical, 9)

                        if i != category.units.count - 1 {
                            Rectangle().fill(Theme.line).frame(height: 1)
                        }
                    }
                }
            }

            Hint(text: i18n.t("un_hint"))
        }
    }

    private func format(_ v: Double) -> String {
        if v == 0 { return "0" }
        let a = abs(v)
        if a >= 1e9 || a < 1e-6 { return String(format: "%.5e", v) }
        return String(format: "%.8g", v)
    }
}
