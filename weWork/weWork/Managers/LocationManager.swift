//
//  LocationManager.swift
//  weWork
//
//  Created by Charlotte  on 07/04/2026.
//

import Foundation
import CoreLocation
import Combine

@MainActor
class LocationManager: NSObject, ObservableObject {
    @Published var isAtWorkLocation = false
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    private let locationManager = CLLocationManager()
    private let workLocations: [WorkLocation] = [
        WorkLocation(name: "Main Office", 
                     latitude: 51.5074, 
                     longitude: -0.1278, 
                     radius: 100) // 100 meters
    ]
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startMonitoring() {
        locationManager.startUpdatingLocation()
    }

    // stop GPS updates when the clock-in screen closes to save battery
    func stopMonitoring() {
        locationManager.stopUpdatingLocation()
    }
    
    func checkIfAtWork(currentLocation: CLLocation) -> Bool {
        return workLocations.contains { workplace in
            let workLocation = CLLocation(latitude: workplace.latitude, 
                                         longitude: workplace.longitude)
            return currentLocation.distance(from: workLocation) <= workplace.radius
        }
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, 
                        didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        isAtWorkLocation = checkIfAtWork(currentLocation: location)
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
}

struct WorkLocation {
    let name: String
    let latitude: Double
    let longitude: Double
    let radius: Double // meters
}