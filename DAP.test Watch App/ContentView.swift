
////  ContentView.swift
////  DAP.test Watch App
////
////  Created by Bashir Mohammad Abdul on 2025/04/28.
////
//
////With Accelemeter,Gyroscope & Magnetometer sensor data view
//
import SwiftUI

struct ContentView: View {
    @StateObject private var motionManager = MotionManager()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                // MARK: - Accelerometer Display (Fixed)
                VStack {
                    Text("Accelerometer").font(.headline)
                    Text("X: \(motionManager.accelX, specifier: "%.2f")")
                    Text("Y: \(motionManager.accelY, specifier: "%.2f")")
                    Text("Z: \(motionManager.accelZ, specifier: "%.2f")")
                }
                
                Divider()
                
                // MARK: - Gyroscope Display
                VStack {
                    Text("Gyroscope").font(.headline)
                    Text("X: \(motionManager.gyroX, specifier: "%.2f")")
                    Text("Y: \(motionManager.gyroY, specifier: "%.2f")")
                    Text("Z: \(motionManager.gyroZ, specifier: "%.2f")")
                }
                
                Divider()

                // MARK: - Magnetometer Display (New)
                VStack {
                    Text("Magnetometer").font(.headline)
                    Text("X: \(motionManager.magnetoX, specifier: "%.2f")")
                    Text("Y: \(motionManager.magnetoY, specifier: "%.2f")")
                    Text("Z: \(motionManager.magnetoZ, specifier: "%.2f")")
                }
                
                Divider().padding(.vertical, 5)
                
                // MARK: - Recording Button
                Button(action: {
                    if motionManager.isRecording {
                        motionManager.stopRecording()
                        // Assuming CSVLogger needs an explicit stop call
                        // If stopRecording() handles everything, this might not be needed
                        CSVLogger.shared.stopLogging()
                    } else {
                        // Start a new CSV file before recording
                        CSVLogger.shared.startLogging()
                        motionManager.startRecording()
                    }
                }) {
                    Text(motionManager.isRecording ? "Stop Recording" : "Start Recording")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(motionManager.isRecording ? Color.red : Color.green)
                        .cornerRadius(10)
                }
                .padding(.top, 5)
            }
            .padding()
        }
        .navigationTitle("Sensor Data")
    }
}





// test code
//
//  ContentView.swift
//  DAP.test Watch App
//
//  Created by Bashir Mohammad Abdul on 2025/04/28.
//

//import SwiftUI
//
//struct ContentView: View {
//    @StateObject private var motionManager = MotionManager()
//    
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 10) {
//                // MARK: - Accelerometer Display
//                VStack {
//                    Text("Accelerometer").font(.headline)
//                    Text("X: \(motionManager.accelX, specifier: "%.2f")")
//                    Text("Y: \(motionManager.accelY, specifier: "%.2f")")
//                    Text("Z: \(motionManager.accelZ, specifier: "%.2f")")
//                }
//                
//                Divider()
//                
//                // MARK: - Gyroscope Display
//                VStack {
//                    Text("Gyroscope").font(.headline)
//                    Text("X: \(motionManager.gyroX, specifier: "%.2f")")
//                    Text("Y: \(motionManager.gyroY, specifier: "%.2f")")
//                    Text("Z: \(motionManager.gyroZ, specifier: "%.2f")")
//                }
//                
//                Divider()
//                
//                // MARK: - Magnetometer Display
//                VStack {
//                    Text("Magnetometer").font(.headline)
//                    Text("X: \(motionManager.magnetoX, specifier: "%.2f")")
//                    Text("Y: \(motionManager.magnetoY, specifier: "%.2f")")
//                    Text("Z: \(motionManager.magnetoZ, specifier: "%.2f")")
//                }
//                
//                Divider()
//                
//                // MARK: - Heart Rate Display
//                VStack {
//                    Text("Heart Rate").font(.headline)
//                    if let hr = motionManager.heartRate {
//                        Text("\(hr, specifier: "%.1f") BPM")
//                            .font(.title3)
//                            .foregroundColor(.red)
//                    } else {
//                        Text("Measuring...")
//                            .foregroundColor(.gray)
//                    }
//                }
//                
//                Divider().padding(.vertical, 5)
//                
//                // MARK: - Recording Button
//                Button(action: {
//                    if motionManager.isRecording {
//                        motionManager.stopRecording()
//                        CSVLogger.shared.stopLogging()
//                    } else {
//                        CSVLogger.shared.startLogging()
//                        motionManager.startRecording()
//                    }
//                }) {
//                    Text(motionManager.isRecording ? "Stop Recording" : "Start Recording")
//                        .fontWeight(.bold)
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                        .background(motionManager.isRecording ? Color.red : Color.green)
//                        .cornerRadius(10)
//                }
//                .padding(.top, 5)
//            }
//            .padding()
//        }
//        .navigationTitle("Sensor Data")
//    }
//}

