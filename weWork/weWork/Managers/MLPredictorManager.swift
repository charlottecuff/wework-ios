//
//  MLPredictionManager.swift
//  weWork
//
//  Created by Charlotte on 21/04/2026.
//

import Foundation
import Combine
import CoreML

@MainActor
class MLPredictionManager: ObservableObject {
    
    // : - Published Properties
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    //  - ML Models
    private lazy var demandModel: DemandForecast? = {
        do {
            let config = MLModelConfiguration()
            return try DemandForecast(configuration: config)
        } catch {
            print(" Failed to load DemandForecast model: \(error)")
            return nil
        }
    }()
    
    private lazy var revenueModel: RevenuePrediction? = {
        do {
            let config = MLModelConfiguration()
            return try RevenuePrediction(configuration: config)
        } catch {
            print(" Failed to load RevenuePrediction model: \(error)")
            return nil
        }
    }()
    
    private lazy var partySizeModel: PartySizePrediction? = {
        do {
            let config = MLModelConfiguration()
            return try PartySizePrediction(configuration: config)
        } catch {
            print(" Failed to load PartySizePrediction model: \(error)")
            return nil
        }
    }()
    
    //  - Prediction Methods
    
    // Predict number of bookings for a specific date and hour
    func predictDemand(for date: Date, hour: Int) -> Int? {
        guard let model = demandModel else {
            errorMessage = "Demand model not loaded"
            return nil
        }
        
        let calendar = Calendar.current
        let year = Int64(calendar.component(.year, from: date))
        let month = Int64(calendar.component(.month, from: date))
        let day = Int64(calendar.component(.day, from: date))
        let dayOfWeek = Int64(calendar.component(.weekday, from: date))
        let weekOfYear = Int64(calendar.component(.weekOfYear, from: date))
        let isWeekend = Int64((dayOfWeek == 1 || dayOfWeek == 7) ? 1 : 0)
        
        do {
            let input = DemandForecastInput(
                year: year,
                month: month,
                day: day,
                dayOfWeek: dayOfWeek,
                hour: Int64(hour),
                isWeekend: isWeekend,
                weekOfYear: weekOfYear
            )
            
            let prediction = try model.prediction(input: input)
            let roundedCount = Int(prediction.bookingCount.rounded())
            
            print(" Demand prediction for \(date) at \(hour):00 = \(roundedCount) bookings")
            return max(0, roundedCount) // Ensure non-negative
            
        } catch {
            print(" Demand prediction failed: \(error)")
            errorMessage = "Prediction failed: \(error.localizedDescription)"
            return nil
        }
    }
    
    // Predict revenue for a booking
    func predictRevenue(dayOfWeek: Int, hour: Int, isWeekend: Bool, timeSlot: String, numberOfPeople: Int) -> Double? {
        guard let model = revenueModel else {
            errorMessage = "Revenue model not loaded"
            return nil
        }
        
        do {
            let input = RevenuePredictionInput(
                dayOfWeek: Int64(dayOfWeek),
                hour: Int64(hour),
                isWeekend: Int64(isWeekend ? 1 : 0),
                timeSlot: timeSlot,
                numberOfPeople: Int64(numberOfPeople)
            )
            
            let prediction = try model.prediction(input: input)
            let revenue = prediction.totalBill
            
            print(" Revenue prediction: £\(String(format: "%.2f", revenue))")
            return max(0, revenue) // Ensure non-negative
            
        } catch {
            print(" Revenue prediction failed: \(error)")
            errorMessage = "Prediction failed: \(error.localizedDescription)"
            return nil
        }
    }
    
    // Predict party size for a time slot
    func predictPartySize(dayOfWeek: Int, hour: Int, isWeekend: Bool, timeSlot: String) -> Int? {
        guard let model = partySizeModel else {
            errorMessage = "Party size model not loaded"
            return nil
        }
        
        do {
            let input = PartySizePredictionInput(
                dayOfWeek: Int64(dayOfWeek),
                hour: Int64(hour),
                isWeekend: Int64(isWeekend ? 1 : 0),
                timeSlot: timeSlot
            )
            
            let prediction = try model.prediction(input: input)
            let partySize = Int(prediction.numberOfPeople.rounded())
            
            print("Party size prediction: \(partySize) people")
            return max(1, partySize) // Ensure at least 1 person
            
        } catch {
            print("Party size prediction failed: \(error)")
            errorMessage = "Prediction failed: \(error.localizedDescription)"
            return nil
        }
    }
    
    //  - Aggregate Predictions
    
    // Get demand predictions for the next 7 days
    func predictWeeklyDemand() -> [(date: Date, hour: Int, demand: Int)] {
        var predictions: [(Date, Int, Int)] = []
        let calendar = Calendar.current
        
        // Predict for next 7 days, key hours only (lunch and dinner)
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: Date()) else { continue }
            
            // Lunch (12pm, 1pm) and Dinner (6pm, 7pm, 8pm)
            let keyHours = [12, 13, 18, 19, 20]
            
            for hour in keyHours {
                if let demand = predictDemand(for: date, hour: hour) {
                    predictions.append((date, hour, demand))
                }
            }
        }
        
        return predictions
    }
    
    // Get total predicted revenue for next 7 days
    func predictWeeklyRevenue() -> Double {
        let weeklyDemand = predictWeeklyDemand()
        var totalRevenue = 0.0
        
        for (date, hour, demand) in weeklyDemand {
            let calendar = Calendar.current
            let dayOfWeek = calendar.component(.weekday, from: date)
            let isWeekend = dayOfWeek == 1 || dayOfWeek == 7
            let timeSlot = hour < 15 ? "lunch" : "dinner"
            
            // Predict party size, then revenue
            if let avgPartySize = predictPartySize(dayOfWeek: dayOfWeek, hour: hour, isWeekend: isWeekend, timeSlot: timeSlot),
               let revenuePerBooking = predictRevenue(dayOfWeek: dayOfWeek, hour: hour, isWeekend: isWeekend, timeSlot: timeSlot, numberOfPeople: avgPartySize) {
                
                totalRevenue += revenuePerBooking * Double(demand)
            }
        }
        
        return totalRevenue
    }
}
