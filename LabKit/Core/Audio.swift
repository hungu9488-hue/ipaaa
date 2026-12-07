import Foundation
import AVFoundation
import Combine

/// Microphone: level meter, waveform frames and a log-spaced spectrum.
final class MicHub: ObservableObject {
    @Published var levelDB: Double = -90
    @Published var peakDB: Double = -90
    @Published var wave: [Float] = Array(repeating: 0, count: 160)
    @Published var spectrum: [Float] = Array(repeating: 0, count: 64)
    @Published var dominantHz: Double = 0
    @Published var running = false
    @Published var denied = false

    private let engine = AVAudioEngine()
    private var sr: Double = 44100
    private var raw: [Float] = []
    private var lastPush = Date.distantPast
    private var waveAccum: [Float] = []
    private let binCount = 64
    private let lowHz: Double = 40
    private let highHz: Double = 8000

    func start() {
        guard !running else { return }
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            guard let self = self else { return }
            if !granted {
                DispatchQueue.main.async { self.denied = true }
                return
            }
            DispatchQueue.main.async { self.begin() }
        }
    }

    private func begin() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement,
                                    options: [.defaultToSpeaker, .mixWithOthers, .allowBluetooth])
            try session.setActive(true)
        } catch {
            denied = true
            return
        }

        let input = engine.inputNode
        let format = input.inputFormat(forBus: 0)
        if format.sampleRate > 0 { sr = format.sampleRate }
        input.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
            self?.handle(buffer)
        }
        engine.prepare()
        do {
            try engine.start()
            running = true
        } catch {
            denied = true
        }
    }

    func stop() {
        if engine.isRunning {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        running = false
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    private func handle(_ buffer: AVAudioPCMBuffer) {
        guard let channel = buffer.floatChannelData?[0] else { return }
        let n = Int(buffer.frameLength)
        guard n > 0 else { return }
        let samples = Array(UnsafeBufferPointer(start: channel, count: n))

        var sum = 0.0
        var peak = 0.0
        for v in samples {
            let a = Double(abs(v))
            sum += a * a
            if a > peak { peak = a }
        }
        let rms = (sum / Double(n)).squareRoot()
        let db = rms > 0 ? 20 * log10(rms) : -90
        let peakDB = peak > 0 ? 20 * log10(peak) : -90

        raw.append(contentsOf: samples)
        if raw.count > 8192 { raw.removeFirst(raw.count - 8192) }

        waveAccum.append(contentsOf: samples)
        if waveAccum.count > 4096 { waveAccum.removeFirst(waveAccum.count - 4096) }

        let now = Date()
        guard now.timeIntervalSince(lastPush) > 1.0 / 22.0 else { return }
        lastPush = now

        let frames = Self.decimate(waveAccum.suffix(2048), to: 160)
        let (spec, dominant) = Self.spectrum(of: Array(waveAccum.suffix(2048)), sampleRate: sr,
                                            bins: binCount, low: lowHz, high: highHz)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.levelDB = db
            self.peakDB = max(peakDB, self.peakDB * 0.98)
            self.wave = frames
            self.spectrum = spec
            self.dominantHz = dominant
        }
    }

    static func decimate(_ values: ArraySlice<Float>, to count: Int) -> [Float] {
        let arr = Array(values)
        guard arr.count > 1, count > 1 else { return Array(repeating: 0, count: count) }
        var out = [Float](repeating: 0, count: count)
        let step = Double(arr.count) / Double(count)
        for k in 0..<count {
            let start = Int(Double(k) * step)
            let end = min(arr.count, max(start + 1, Int(Double(k + 1) * step)))
            var m: Float = 0
            for j in start..<end { m = max(m, abs(arr[j])) }
            out[k] = m
        }
        return out
    }

    static func spectrum(of samples: [Float], sampleRate: Double, bins: Int,
                         low: Double, high: Double) -> ([Float], Double) {
        guard samples.count >= 512, sampleRate > 0 else {
            return (Array(repeating: 0, count: bins), 0)
        }
        let n = min(1024, samples.count)
        let window = Array(samples.suffix(n))
        let twoPi = 2 * Double.pi

        var mags = [Float](repeating: 0, count: bins)
        var best: Double = 0
        var bestHz: Double = 0

        for b in 0..<bins {
            let t = Double(b) / Double(bins - 1)
            let f = low * pow(high / low, t)
            var re = 0.0
            var im = 0.0
            var k = 0
            while k < n {
                let hann = 0.5 - 0.5 * cos(twoPi * Double(k) / Double(n - 1))
                let angle = twoPi * f * Double(k) / sampleRate
                let v = Double(window[k]) * hann
                re += v * cos(angle)
                im -= v * sin(angle)
                k += 2
            }
            let mag = (re * re + im * im).squareRoot() * 2 / Double(n / 2)
            let db = mag > 0 ? 20 * log10(mag) : -100
            let norm = Float(max(0, min(1, (db + 90) / 90)))
            mags[b] = norm
            if Double(norm) > best {
                best = Double(norm)
                bestHz = f
            }
        }
        return (mags, best > 0.15 ? bestHz : 0)
    }
}

/// Sine generator built from a looping buffer (20 Hz … 8 kHz).
final class TonePlayer: ObservableObject {
    @Published var playing = false
    @Published var frequency: Double = 440
    @Published var volume: Double = 0.4

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var format: AVAudioFormat

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    func start() {
        guard !playing else { play(frequency); return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            player.volume = Float(volume)
            playing = true
            play(frequency)
        } catch {
            playing = false
        }
    }

    func play(_ hz: Double) {
        frequency = hz
        guard playing else { return }
        guard let buffer = makeBuffer(hz) else { return }
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
        if !player.isPlaying { player.play() }
    }

    func stop() {
        player.stop()
        engine.pause()
        playing = false
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func setVolume(_ v: Double) {
        volume = v
        player.volume = Float(v)
    }

    private func makeBuffer(_ hz: Double) -> AVAudioPCMBuffer? {
        let sr = format.sampleRate
        let frames = AVAudioFrameCount(sr)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buffer.frameLength = frames
        guard let data = buffer.floatChannelData?[0] else { return nil }
        let total = Int(frames)
        let fade = min(400, total / 20)
        for i in 0..<total {
            let v = Float(sin(2 * Double.pi * hz * Double(i) / sr)) * 0.85
            var env: Float = 1
            if i < fade { env = Float(i) / Float(fade) }
            if i > total - fade { env = Float(total - i) / Float(fade) }
            data[i] = v * env
        }
        return buffer
    }

    /// Wavelength in metres for the current frequency.
    func wavelength() -> Double {
        frequency > 0 ? 343.0 / frequency : 0
    }
}

/// Voice recorder with playback progress.
final class SoundRecorder: NSObject, ObservableObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    @Published var recording = false
    @Published var playing = false
    @Published var duration: Double = 0
    @Published var position: Double = 0
    @Published var level: Double = -90
    @Published var denied = false
    @Published var hasFile = false
    @Published var fileURL: URL?

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?

    func toggleRecord() {
        recording ? stopRecord() : startRecord()
    }

    private func startRecord() {
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            guard let self = self else { return }
            guard granted else {
                DispatchQueue.main.async { self.denied = true }
                return
            }
            DispatchQueue.main.async { self.beginRecord() }
        }
    }

    private func beginRecord() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
        } catch {
            denied = true
            return
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("labkit-\(Int(Date().timeIntervalSince1970)).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            let rec = try AVAudioRecorder(url: url, settings: settings)
            rec.delegate = self
            rec.isMeteringEnabled = true
            rec.record()
            recorder = rec
            fileURL = url
            hasFile = true
            recording = true
            duration = 0
            position = 0
            startTimer()
        } catch {
            denied = true
        }
    }

    func stopRecord() {
        recorder?.stop()
        recording = false
        timer?.invalidate()
        duration = recorder?.currentTime ?? 0
    }

    func play() {
        guard let url = fileURL else { return }
        if playing {
            player?.pause()
            playing = false
            return
        }
        if let p = player, p.url == url, !p.isPlaying {
            p.play()
            playing = true
            startTimer()
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.play()
            player = p
            duration = p.duration
            playing = true
            startTimer()
        } catch {
            playing = false
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.recording {
                self.recorder?.updateMeters()
                if let v = self.recorder?.averagePower(forChannel: 0) {
                    self.level = Double(v)
                }
                self.duration = self.recorder?.currentTime ?? 0
            } else if let p = self.player, p.isPlaying {
                self.position = p.currentTime
            }
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        playing = false
        position = 0
    }
}
