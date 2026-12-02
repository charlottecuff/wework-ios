/**
 * Booking Data Generator
 * Generates realistic restaurant booking data with weighted distributions
 * for time slots, party sizes, and spending patterns.
 */

/**
 * Generate bookings for a specified number of months
 * @param {number} months - Number of months of historical data to generate
 * @returns {Array} Array of booking objects
 */
function generateBookings(months = 12) {
  const bookings = [];
  const endDate = new Date();
  const startDate = new Date();
  startDate.setMonth(startDate.getMonth() - months);

  console.log(`[BookingGenerator] Generating ${months} months of booking data...`);
  console.log(`[BookingGenerator] Date range: ${startDate.toDateString()} to ${endDate.toDateString()}`);

  let currentDate = new Date(startDate);
  
  while (currentDate <= endDate) {
    const dayOfWeek = currentDate.getDay(); // 0=Sunday, 6=Saturday
    const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
    
    // Number of bookings per day (weekends busier)
    const bookingsPerDay = isWeekend 
      ? randomInt(100, 125)   // Weekends: 100-125 bookings
      : randomInt(40, 60);   // Weekdays: 40-60 bookings
    
    for (let i = 0; i < bookingsPerDay; i++) {
      const booking = generateSingleBooking(new Date(currentDate), isWeekend);
      bookings.push(booking);
    }
    
    // Move to next day
    currentDate.setDate(currentDate.getDate() + 1);
  }

  console.log(`[BookingGenerator] Generated ${bookings.length} bookings`);
  return bookings;
}

/**
 * Generate bookings for future days (starting from today)
 * @param {number} days - Number of days to generate (forward from today)
 * @returns {Array} Array of booking objects
 */
function generateFutureBookings(days = 10) {
  const bookings = [];
  const startDate = new Date(); // Today
  const endDate = new Date();
  endDate.setDate(endDate.getDate() + days);

  console.log(`[BookingGenerator] Generating ${days} days of future booking data...`);
  console.log(`[BookingGenerator] Date range: ${startDate.toDateString()} to ${endDate.toDateString()}`);

  let currentDate = new Date(startDate);
  
  while (currentDate <= endDate) {
    const dayOfWeek = currentDate.getDay(); // 0=Sunday, 6=Saturday
    const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
    
    // Number of bookings per day (weekends busier)
    const bookingsPerDay = isWeekend 
      ? randomInt(100, 125)   // Weekends: 100-125 bookings
      : randomInt(40, 60);   // Weekdays: 40-60 bookings
    
    for (let i = 0; i < bookingsPerDay; i++) {
      const booking = generateSingleBooking(new Date(currentDate), isWeekend);
      bookings.push(booking);
    }
    
    // Move to next day
    currentDate.setDate(currentDate.getDate() + 1);
  }

  console.log(`[BookingGenerator] Generated ${bookings.length} bookings`);
  return bookings;
}

/**
 * Generate a single booking with realistic attributes
 * @param {Date} date - The date for the booking
 * @param {boolean} isWeekend - Whether it's a weekend
 * @returns {Object} Booking object
 */
function generateSingleBooking(date, isWeekend) {
  const hour = selectWeightedHour(isWeekend);
  const minute = randomInt(0, 59);
  
  const bookingDateTime = new Date(date);
  bookingDateTime.setHours(hour, minute, 0, 0);
  
  const numberOfPeople = selectWeightedPartySize();
  const timeSlot = getTimeSlot(hour);
  const spendPerHead = calculateSpendPerHead(timeSlot);
  const totalBill = numberOfPeople * spendPerHead;
  const status = selectStatus();
  
  return {
    id: generateId(),
    dateTime: bookingDateTime,
    numberOfPeople: numberOfPeople,
    spendPerHead: parseFloat(spendPerHead.toFixed(2)),
    totalBill: parseFloat(totalBill.toFixed(2)),
    status: status
  };
}

/**
 * Select hour with weighted distribution for peak times
 * @param {boolean} isWeekend - Whether it's a weekend
 * @returns {number} Hour (0-23)
 */
function selectWeightedHour(isWeekend) {
  const rand = Math.random();
  
  if (isWeekend) {
    // Weekend distribution: spread throughout day with peaks
    if (rand < 0.15) return randomInt(10, 11);  // 15% Late breakfast/brunch
    if (rand < 0.40) return randomInt(12, 14);  // 25% Lunch (12-2pm)
    if (rand < 0.50) return randomInt(15, 17);  // 10% Afternoon
    if (rand < 0.90) return randomInt(18, 20);  // 40% Dinner peak (6-8pm)
    return randomInt(21, 22);                   // 10% Late dinner
  } else {
    // Weekday distribution: strong lunch and dinner peaks
    if (rand < 0.05) return randomInt(8, 10);   // 5% Breakfast
    if (rand < 0.40) return randomInt(12, 13);  // 35% Lunch rush (12-1pm)
    if (rand < 0.45) return randomInt(14, 17);  // 5% Afternoon (quiet)
    if (rand < 0.90) return randomInt(18, 20);  // 45% Dinner peak (6-8pm)
    return randomInt(21, 22);                   // 10% Late dinner
  }
}

/**
 * Select party size with weighted distribution
 * 2-4 people most common, occasional large groups
 * @returns {number} Number of people
 */
function selectWeightedPartySize() {
  const rand = Math.random();
  
  if (rand < 0.40) return 2;              // 40% Couples/pairs
  if (rand < 0.65) return randomInt(3, 4); // 25% Small groups (3-4)
  if (rand < 0.85) return randomInt(5, 6); // 20% Medium groups (5-6)
  if (rand < 0.95) return randomInt(7, 10); // 10% Large groups (7-10)
  return randomInt(11, 20);               // 5% Events/parties (11-20)
}

/**
 * Calculate spend per head based on time slot
 * @param {string} timeSlot - 'breakfast', 'lunch', or 'dinner'
 * @returns {number} Spend per person in pounds
 */
function calculateSpendPerHead(timeSlot) {
  let baseSpend;
  
  switch (timeSlot) {
    case 'breakfast':
      baseSpend = randomFloat(8, 15);   // £12-25 per person
      break;
    case 'lunch':
      baseSpend = randomFloat(12, 25);  // £18-30 per person
      break;
    case 'dinner':
      baseSpend = randomFloat(20, 45);  // £25-55 per person
      break;
    default:
      baseSpend = randomFloat(15, 30);
  }
  
  // Add +/-20% variation for realism
  const variation = randomFloat(0.8, 1.2);
  return baseSpend * variation;
}

/**
 * Determine time slot based on hour
 * @param {number} hour - Hour of day (0-23)
 * @returns {string} 'breakfast', 'lunch', or 'dinner'
 */
function getTimeSlot(hour) {
  if (hour < 11) return 'breakfast';
  if (hour < 15) return 'lunch';
  return 'dinner';
}

/**
 * Select booking status with realistic distribution
 * @returns {string} Status
 */
function selectStatus() {
  const rand = Math.random();
  
  if (rand < 0.03) return 'cancelled';  // 3% cancellations
  if (rand < 0.08) return 'noShow';     // 5% no-shows
  if (rand < 0.15) return 'confirmed';  // 7% upcoming/confirmed
  return 'completed';                   // 85% completed
}

/**
 * Generate unique ID for booking
 * @returns {string} UUID-like string
 */
function generateId() {
  return 'BK-' + Date.now() + '-' + Math.random().toString(36).substr(2, 9);
}

// Helper functions

/**
 * Generate random integer between min and max (inclusive)
 * @param {number} min - Minimum value
 * @param {number} max - Maximum value
 * @returns {number} Random integer
 */
function randomInt(min, max) {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

/**
 * Generate random float between min and max
 * @param {number} min - Minimum value
 * @param {number} max - Maximum value
 * @returns {number} Random float
 */
function randomFloat(min, max) {
  return Math.random() * (max - min) + min;
}

// Export the main function
module.exports = { 
  generateBookings,
  generateFutureBookings  
};