////
////  MotionManager.swift
////  DAP.test
////
////  Created by Bashir Mohammad Abdul on 2025/04/30.
//////With Accelemeter & Gyroscope  sensor access
//
import Foundation
import CoreMotion
import WatchConnectivity

class MotionManager: NSObject, ObservableObject, WCSessionDelegate {
    
    private var motionManager = CMMotionManager()
    
    // MARK: - Published Properties
    @Published var accelX: Double = 0.0
    @Published var accelY: Double = 0.0
    @Published var accelZ: Double = 0.0
    
    @Published var gyroX: Double = 0.0
    @Published var gyroY: Double = 0.0
    @Published var gyroZ: Double = 0.0
    
    @Published var magnetoX: Double = 0.0
    @Published var magnetoY: Double = 0.0
    @Published var magnetoZ: Double = 0.0
    
    @Published var isRecording: Bool = false
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
    
    // MARK: - Motion Updates
    
    func startAllUpdates() {
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 5.0 // 5 Hz frequency
            
            motionManager.startDeviceMotionUpdates(using: .xArbitraryCorrectedZVertical, to: .main) { [weak self] (motion, error) in
                guard let self = self, let motion = motion, self.isRecording else {
                    if let error = error {
                        print("Device Motion update error: \(error.localizedDescription)")
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    // 1. Accelerometer Data
                    let accel = motion.userAcceleration
                    self.accelX = accel.x
                    self.accelY = accel.y
                    self.accelZ = accel.z
                    CSVLogger.shared.save(x: accel.x, y: accel.y, z: accel.z, type: "accel")

                    // 2. Gyroscope Data
                    let gyro = motion.rotationRate
                    self.gyroX = gyro.x
                    self.gyroY = gyro.y
                    self.gyroZ = gyro.z
                    CSVLogger.shared.save(x: gyro.x, y: gyro.y, z: gyro.z, type: "gyro")

                    // 3. Magnetometer Data
                    let magneto = motion.magneticField.field
                    self.magnetoX = magneto.x
                    self.magnetoY = magneto.y
                    self.magnetoZ = magneto.z
                    print("Magneto: x:\(magneto.x), y:\(magneto.y), z:\(magneto.z)")
                    CSVLogger.shared.save(x: magneto.x, y: magneto.y, z: magneto.z, type: "magneto")
                }
            }
        } else {
            print("Device Motion is not available on this device.")
        }
    }
    
    func stopUpdates() {
        motionManager.stopDeviceMotionUpdates()
        print("All motion updates stopped.")
    }
    
    // MARK: - Recording Control
    
    func startRecording() {
        guard !isRecording else { return }
        isRecording = true
        
        startAllUpdates()
    }

    func stopRecording() {
        guard isRecording else { return }
        isRecording = false
        stopUpdates()
        
        print("Stopping recording and attempting transfer...")
        transferCSVToiPhone()
    }
    
    // MARK: - WCSession File Transfer
    
    private func transferCSVToiPhone() {
        let fileURL = CSVLogger.shared.getLogFileURL()
        if WCSession.isSupported() && WCSession.default.activationState == .activated && WCSession.default.isReachable {
            WCSession.default.transferFile(fileURL, metadata: ["filename": fileURL.lastPathComponent])
            print("Transferring CSV to iPhone: \(fileURL.lastPathComponent)")
        } else {
            print("WCSession not ready or companion app not reachable for file transfer.")
        }
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("WCSession activated with state: \(activationState.rawValue)")
        if let error = error {
            print("WCSession activation error: \(error.localizedDescription)")
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        print("WCSession reachability changed: \(session.isReachable)")
    }
    
    func session(_ session: WCSession, didFinish fileTransfer: WCSessionFileTransfer, error: Error?) {
        if let error = error {
            print("File transfer failed with error: \(error.localizedDescription)")
        } else {
            print("File transfer successful: \(fileTransfer.file.fileURL.lastPathComponent)")
        }
    }
}


//test code

//import Foundation
//import CoreMotion
//import HealthKit
//import Combine
//
//class MotionManager: NSObject, ObservableObject {
//    private var motionManager = CMMotionManager()
//    private var timer: Timer?
//    private var heartRateManager = HeartRateManager()
//    
//    @Published var accelX: Double = 0.0
//    @Published var accelY: Double = 0.0
//    @Published var accelZ: Double = 0.0
//    
//    @Published var gyroX: Double = 0.0
//    @Published var gyroY: Double = 0.0
//    @Published var gyroZ: Double = 0.0
//    
//    @Published var magnetoX: Double = 0.0
//    @Published var magnetoY: Double = 0.0
//    @Published var magnetoZ: Double = 0.0
//    
//    @Published var heartRate: Double? = nil
//    @Published var isRecording = false
//    
//    private let motionQueue = OperationQueue()
//    
//    override init() {
//        super.init()
//        setupHeartRate()
//    }
//    
//    // MARK: - Heart Rate Setup
//    private func setupHeartRate() {
//        heartRateManager.onHeartRateUpdate = { [weak self] hr, _ in
//            DispatchQueue.main.async {
//                self?.heartRate = hr
//            }
//        }
//        heartRateManager.startHeartRateMonitoring()
//    }
//    
//    // MARK: - Start Recording
//    func startRecording() {
//        isRecording = true
//        startMotionUpdates()
//    }
//    
//    // MARK: - Stop Recording
//    func stopRecording() {
//        isRecording = false
//        motionManager.stopAccelerometerUpdates()
//        motionManager.stopGyroUpdates()
//        motionManager.stopMagnetometerUpdates()
//    }
//    
//    // MARK: - Motion Updates
//    private func startMotionUpdates() {
//        motionManager.deviceMotionUpdateInterval = 1.0 / 50.0 // 50 Hz
//        
//        // Accelerometer
//        if motionManager.isAccelerometerAvailable {
//            motionManager.startAccelerometerUpdates(to: motionQueue) { [weak self] data, _ in
//                guard let self = self, let data = data else { return }
//                DispatchQueue.main.async {
//                    self.accelX = data.acceleration.x
//                    self.accelY = data.acceleration.y
//                    self.accelZ = data.acceleration.z
//                }
//            }
//        }
//        
//        // Gyroscope
//        if motionManager.isGyroAvailable {
//            motionManager.startGyroUpdates(to: motionQueue) { [weak self] data, _ in
//                guard let self = self, let data = data else { return }
//                DispatchQueue.main.async {
//                    self.gyroX = data.rotationRate.x
//                    self.gyroY = data.rotationRate.y
//                    self.gyroZ = data.rotationRate.z
//                }
//            }
//        }
//        
//        // Magnetometer
//        if motionManager.isMagnetometerAvailable {
//            motionManager.startMagnetometerUpdates(to: motionQueue) { [weak self] data, _ in
//                guard let self = self, let data = data else { return }
//                DispatchQueue.main.async {
//                    self.magnetoX = data.magneticField.x
//                    self.magnetoY = data.magneticField.y
//                    self.magnetoZ = data.magneticField.z
//                }
//            }
//        }
//    }
//}

