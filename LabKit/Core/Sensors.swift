import Foundation
import CoreMotion
import CoreLocation

struct Vec3: Equatable {
    var x: Double = 0
    var y: Double = 0
    var z: Double = 0

    var magnitude: Double { (x * x + y * y + z * z).squareRoot() }
}

/// Accelerometer, gyroscope, gravity, rotation and magnetic field at 50 Hz.
final class MotionHub: ObservableObject {
    @Published var accel = Vec3()          // m/s², gravity included
    @Published var linear = Vec3()         // m/s², gravity removed
    @Published var gyro = Vec3()           // rad/s
    @Published var gravity = Vec3()        // m/s²
    @Published var magnetic = Vec3()       // µT
    @Published var attitude = Vec3()       // degrees (pitch, roll, yaw)
    @Published var hasMagnetometer = false
    @Published var running = false

    private let manager = CMMotionManager()

    func start(_ hz: Double = 50) {
        guard manager.isDeviceMotionAvailable, !running else { return }
        manager.deviceMotionUpdateInterval = 1.0 / hz
        manager.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { [weak self] motion, _ in
            guard let self = self, let m = motion else { return }
            let g = 9.80665
            self.gravity = Vec3(x: m.gravity.x * g, y: m.gravity.y * g, z: m.gravity.z * g)
            self.linear = Vec3(x: m.userAcceleration.x * g,
                               y: m.userAcceleration.y * g,
                               z: m.userAcceleration.z * g)
            self.accel = Vec3(x: self.gravity.x + self.linear.x,
                              y: self.gravity.y + self.linear.y,
                              z: self.gravity.z + self.linear.z)
            self.gyro = Vec3(x: m.rotationRate.x, y: m.rotationRate.y, z: m.rotationRate.z)
            self.magnetic = Vec3(x: m.magneticField.field.x,
                                 y: m.magneticField.field.y,
                                 z: m.magneticField.field.z)
            self.attitude = Vec3(x: m.attitude.pitch * 180 / .pi,
                                 y: m.attitude.roll * 180 / .pi,
                                 z: m.attitude.yaw * 180 / .pi)
            if !self.running { self.running = true }
        }
        hasMagnetometer = manager.isMagnetometerAvailable
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        running = false
    }
}

/// Barometric pressure and relative altitude.
final class BaroHub: ObservableObject {
    @Published var pressureHPa: Double = 0
    @Published var relativeAltitude: Double = 0
    @Published var available = true
    @Published var running = false

    private let altimeter = CMAltimeter()

    func start() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else {
            available = false
            return
        }
        guard !running else { return }
        running = true
        altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let d = data else { return }
            self.pressureHPa = d.pressure.doubleValue * 10.0   // kPa -> hPa
            self.relativeAltitude = d.relativeAltitude.doubleValue
        }
    }

    func stop() {
        altimeter.stopRelativeAltitudeUpdates()
        running = false
    }
}

/// GPS track: speed, distance, altitude, accuracy.
final class LocationHub: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var speed: Double = 0            // m/s
    @Published var maxSpeed: Double = 0
    @Published var distance: Double = 0         // m
    @Published var altitude: Double = 0
    @Published var latitude: Double = 0
    @Published var longitude: Double = 0
    @Published var accuracy: Double = 0
    @Published var hasFix = false
    @Published var denied = false
    @Published var running = false

    private let manager = CLLocationManager()
    private var last: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 1
    }

    func start() {
        guard !running else { return }
        running = true
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func stop() {
        manager.stopUpdatingLocation()
        running = false
    }

    func reset() {
        last = nil
        distance = 0
        maxSpeed = 0
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        latitude = loc.coordinate.latitude
        longitude = loc.coordinate.longitude
        altitude = loc.altitude
        accuracy = loc.horizontalAccuracy
        let s = max(0, loc.speed)
        speed = s
        maxSpeed = max(maxSpeed, s)
        hasFix = true
        if let prev = last, loc.horizontalAccuracy < 50, prev.horizontalAccuracy < 50 {
            let d = loc.distance(from: prev)
            if d > 0.5 && d < 200 { distance += d }
        }
        last = loc
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let e = error as? CLError, e.code == .denied { denied = true }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .denied, .restricted: denied = true
        default: denied = false
        }
    }
}

/// Magnetic / true heading for the compass tool.
final class HeadingHub: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var magneticHeading: Double = 0
    @Published var trueHeading: Double = 0
    @Published var accuracy: Double = -1
    @Published var available = true

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func start() {
        guard CLLocationManager.headingAvailable() else {
            available = false
            return
        }
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        magneticHeading = newHeading.magneticHeading
        trueHeading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        accuracy = newHeading.headingAccuracy
    }
}
