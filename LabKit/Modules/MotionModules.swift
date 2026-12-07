import SwiftUI
import CoreMotion

// MARK: - Pendulum

struct PendulumModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var motion = MotionHub()

    @State private var lengthCm: Double = 50
    @State private var swings = 0
    @State private var period: Double = 0
    @State private var lastCross = Date.distantPast
    @State private var armed = false
    @State private var listening = false

    private var gravity: Double {
        guard period > 0 else { return 0 }
        let l = lengthCm / 100
        return 4 * Double.pi * Double.pi * l / (period * period)
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_pendulum"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(i18n.t("pe_len"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        Spacer()
                        Text("\(Int(lengthCm)) cm")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(module.color)
                    }
                    Slider(value: $lengthCm, in: 10 ... 150, step: 1)
                        .accentColor(module.color)
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("pe_count"), value: "\(swings)", tint: module.color)
                Readout(label: i18n.t("pe_period"), value: Fmt.num(period, 3), unit: "s", tint: Theme.blue)
            }

            Panel {
                VStack(alignment: .leading, spacing: 6) {
                    Text(i18n.t("pe_g"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(gravity, 2))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(gravity > 0 ? Theme.green : Theme.dim)
                        Text("m/s²")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.dim)
                    }
                    if gravity > 0 {
                        Text(gravity > 9.6 && gravity < 10.0 ? "≈ 9.81" : "")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.dim)
                    }
                }
            }

            Hint(text: i18n.t(listening ? "pe_wait" : "pe_hint"))

            PillButton(title: i18n.t(listening ? "so_stop" : "mo_run"),
                       tint: module.color) {
                if listening {
                    motion.stop()
                    listening = false
                } else {
                    swings = 0
                    period = 0
                    armed = false
                    lastCross = .distantPast
                    motion.start(50)
                    listening = true
                }
            }
        }
        .onReceive(motion.$accel) { a in
            guard listening else { return }
            // detect a swing when the tangential acceleration crosses zero
            let signal = a.y
            if !armed && abs(signal) > 1.2 {
                armed = true
                return
            }
            if armed && signal < 0 && abs(signal) > 0.35 {
                armed = false
                let now = Date()
                if lastCross != .distantPast {
                    let dt = now.timeIntervalSince(lastCross)
                    if dt > 0.15 && dt < 4 {
                        period = dt * 2
                    }
                }
                lastCross = now
                swings += 1
            }
        }
        .onDisappear {
            motion.stop()
            listening = false
        }
    }
}

// MARK: - Magnetometer

struct MagneticModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var motion = MotionHub()
    @State private var baseline: Double = 0
    @State private var hasBaseline = false
    @State private var maxSeen: Double = 0

    private var field: Double { motion.magnetic.magnitude }
    private var delta: Double { hasBaseline ? field - baseline : 0 }

    var body: some View {
        ToolScreen(title: i18n.t("m_magnetic"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(i18n.t("m_magnetic"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(field, 1))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(module.color)
                        Text("µT")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.dim)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.bg)
                            Capsule()
                                .fill(module.color)
                                .frame(width: max(4, min(1, field / 300) * geo.size.width))
                        }
                    }
                    .frame(height: 12)
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("mg_base"), value: Fmt.num(baseline, 1), unit: "µT", tint: Theme.dim)
                Readout(label: i18n.t("mg_delta"), value: (delta >= 0 ? "+" : "") + Fmt.num(delta, 1),
                        unit: "µT", tint: abs(delta) > 20 ? Theme.amber : Theme.green)
            }

            if abs(delta) > 60 {
                Text(i18n.t("mg_near"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.amber)
            } else if abs(delta) > 20 {
                Text(i18n.t("mg_detect"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.green)
            }

            Hint(text: i18n.t("mg_hint"))

            PillButton(title: i18n.t("mg_base"), tint: module.color, filled: false) {
                baseline = field
                hasBaseline = true
            }
        }
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
    }
}

// MARK: - Barometer

struct BarometerModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var baro = BaroHub()
    @State private var zero: Double?
    @State private var seaLevel: Double = 1013.25
    @State private var history: [Double] = []

    private var change: Double {
        guard let z = zero else { return 0 }
        return baro.relativeAltitude - z
    }

    private var trendKey: String {
        guard history.count > 6 else { return "ba_steady" }
        let first = history.prefix(3).reduce(0, +) / 3
        let last = history.suffix(3).reduce(0, +) / 3
        let diff = last - first
        if diff > 0.15 { return "ba_rising" }
        if diff < -0.15 { return "ba_falling" }
        return "ba_steady"
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_baro"), tint: module.color) {
            if !baro.available {
                EmptyNote(text: i18n.t("cp_need"))
            }

            Panel {
                VStack(alignment: .leading, spacing: 6) {
                    Text(i18n.t("ba_alt"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(change, 2))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(module.color)
                        Text("m")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.dim)
                    }
                    Sparkline(values: history, tint: module.color)
                        .frame(height: 70)
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("s_pressure"), value: Fmt.num(baro.pressureHPa, 2), unit: "hPa", tint: Theme.blue)
                Readout(label: i18n.t("ba_trend"), value: i18n.t(trendKey), tint: Theme.amber)
            }

            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(i18n.t("ba_sea"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        Spacer()
                        Text("\(Fmt.num(seaLevel, 1)) hPa")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(module.color)
                    }
                    Slider(value: $seaLevel, in: 950 ... 1050, step: 0.5)
                        .accentColor(module.color)
                    Text("\(i18n.t("ba_alt")): \(Fmt.num(altitudeFromPressure(), 0)) m")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.dim)
                }
            }

            Hint(text: i18n.t("ba_hint"))

            PillButton(title: i18n.t("ba_zero"), tint: module.color, filled: false) {
                zero = baro.relativeAltitude
            }
        }
        .onAppear {
            baro.start()
            history = []
        }
        .onDisappear { baro.stop() }
        .onReceive(baro.$pressureHPa) { p in
            guard p > 0 else { return }
            history.append(p)
            if history.count > 120 { history.removeFirst(history.count - 120) }
        }
    }

    private func altitudeFromPressure() -> Double {
        let p = baro.pressureHPa
        guard p > 0, seaLevel > 0 else { return 0 }
        return 44330 * (1 - pow(p / seaLevel, 1 / 5.255))
    }
}

struct Sparkline: View {
    let values: [Double]
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            let minV = values.min() ?? 0
            let maxV = values.max() ?? 1
            let span = max(0.001, maxV - minV)
            var path = Path()
            if values.count > 1 {
                for (i, v) in values.enumerated() {
                    let x = geo.size.width * CGFloat(i) / CGFloat(values.count - 1)
                    let y = geo.size.height * (1 - CGFloat((v - minV) / span))
                    if i == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Theme.bg)
                path.stroke(tint, lineWidth: 1.8)
            }
        }
    }
}

// MARK: - GPS

struct GpsModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @StateObject private var loc = LocationHub()

    var body: some View {
        ToolScreen(title: i18n.t("m_gps"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 6) {
                    Text(i18n.t("gp_dist"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Fmt.num(loc.distance, 0))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(module.color)
                        Text("m")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.dim)
                    }
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("gp_speed"), value: Fmt.num(loc.speed * 3.6, 1), unit: "km/h", tint: Theme.green)
                Readout(label: i18n.t("gp_max"), value: Fmt.num(loc.maxSpeed * 3.6, 1), unit: "km/h", tint: Theme.amber)
            }

            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    row(i18n.t("gp_lat"), Fmt.num(loc.latitude, 6))
                    row(i18n.t("gp_lon"), Fmt.num(loc.longitude, 6))
                    row(i18n.t("gp_alt"), "\(Fmt.num(loc.altitude, 1)) m")
                    row(i18n.t("gp_acc"), "±\(Fmt.num(loc.accuracy, 1)) m")
                }
            }

            if loc.denied {
                EmptyNote(text: i18n.t("gp_perm"))
            } else if !loc.hasFix {
                EmptyNote(text: i18n.t("gp_wait"))
            }

            Hint(text: i18n.t("gp_hint"))

            HStack(spacing: 10) {
                PillButton(title: i18n.t(loc.running ? "so_stop" : "gp_live"), tint: module.color) {
                    if loc.running {
                        loc.stop()
                    } else {
                        loc.start()
                    }
                }
                PillButton(title: i18n.t("d_clear"), tint: Theme.blue, filled: false) {
                    loc.reset()
                }
            }
        }
        .onDisappear { loc.stop() }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(Theme.dim)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(Theme.text)
        }
    }
}

// MARK: - Projectile motion

struct MotionModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var v0: Double = 20
    @State private var angle: Double = 45
    @State private var start: Date?
    @State private var running = false

    private let g = 9.80665

    private var radians: Double { angle * Double.pi / 180 }
    private var flightTime: Double { 2 * v0 * sin(radians) / g }
    private var maxHeight: Double { pow(v0 * sin(radians), 2) / (2 * g) }
    private var range: Double { v0 * v0 * sin(2 * radians) / g }

    var body: some View {
        ToolScreen(title: i18n.t("m_motion"), tint: module.color) {
            Panel(pad: 10) {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let t = currentTime(timeline.date)
                        draw(context, size, time: t)
                    }
                }
                .frame(height: 220)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.bg))
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("mo_hmax"), value: Fmt.num(maxHeight, 1), unit: "m", tint: module.color)
                Readout(label: i18n.t("mo_range"), value: Fmt.num(range, 1), unit: "m", tint: Theme.blue)
            }
            Readout(label: i18n.t("mo_time"), value: Fmt.num(flightTime, 2), unit: "s", tint: Theme.amber)

            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    sliderRow(i18n.t("mo_v0"), value: $v0, range: 1 ... 60, unit: "m/s")
                    sliderRow(i18n.t("mo_angle"), value: $angle, range: 1 ... 89, unit: "°")
                }
            }

            PillButton(title: i18n.t(running ? "mo_stop" : "mo_run"), tint: module.color) {
                if running {
                    running = false
                    start = nil
                } else {
                    start = Date()
                    running = true
                }
            }
        }
    }

    private func currentTime(_ now: Date) -> Double {
        guard let s = start, running else { return 0 }
        let t = now.timeIntervalSince(s)
        return min(t, flightTime)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize, time t: Double) {
        let pad: CGFloat = 24
        let w = size.width - pad * 2
        let h = size.height - pad * 2
        let r = max(range, 1)
        let mh = max(maxHeight, 1)

        var axis = Path()
        axis.move(to: CGPoint(x: pad, y: size.height - pad))
        axis.addLine(to: CGPoint(x: size.width - pad, y: size.height - pad))
        axis.move(to: CGPoint(x: pad, y: pad))
        axis.addLine(to: CGPoint(x: pad, y: size.height - pad))
        context.stroke(axis, with: .color(Theme.line), lineWidth: 1)

        var path = Path()
        let steps = 90
        for i in 0...steps {
            let tt = flightTime * Double(i) / Double(steps)
            let x = v0 * cos(radians) * tt
            let y = v0 * sin(radians) * tt - 0.5 * g * tt * tt
            let px = pad + CGFloat(x / r) * w
            let py = size.height - pad - CGFloat(max(0, y) / mh) * h
            let point = CGPoint(x: px, y: min(size.height - pad, py))
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        context.stroke(path, with: .color(module.color.opacity(0.65)), lineWidth: 1.4)

        let px = v0 * cos(radians) * t
        let py = v0 * sin(radians) * t - 0.5 * g * t * t
        let bx = pad + CGFloat(px / r) * w
        let by = size.height - pad - CGFloat(max(0, py) / mh) * h
        let rect = CGRect(x: bx - 6, y: by - 6, width: 12, height: 12)
        context.fill(Path(ellipseIn: rect), with: .color(module.color))
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.dim)
                Spacer()
                Text("\(Fmt.num(value.wrappedValue, 1)) \(unit)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(module.color)
            }
            Slider(value: value, in: range)
                .accentColor(module.color)
        }
    }
}
