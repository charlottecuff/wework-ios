/**
 * Firestore Seeder - Main Entry Point
 * Seeds realistic booking data to Firestore for WeWork app
 */

const admin = require('firebase-admin');
const { generateBookings, generateFutureBookings } = require('./generators/bookingGenerator');
const { generateSalesFromBookings } = require('./generators/salesGenerator');

// CONFIGURATION
const MONTHS_OF_DATA = 10;  // Generate 10 months 
const DAYS_OF_DATA = 10;   // Generate 10 days of future data
const BATCH_SIZE = 500;     // Firestore limit: 500 operations per batch

/**
 * Initialize Firebase Admin SDK with service account
 */
function initializeFirebase() {
  try {
    const serviceAccount = require('../.secrets/serviceAccountKey.json');
    
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    
    console.log('[Seeder] Firebase Admin initialized successfully');
    return admin.firestore();
  } catch (error) {
    console.error('[Seeder] Failed to initialize Firebase:', error.message);
    process.exit(1);
  }
}

/**
 * Write bookings to Firestore in batches
 * @param {FirebaseFirestore.Firestore} db - Firestore instance
 * @param {Array} bookings - Array of booking objects
 */
async function seedBookings(db, bookings) {
  console.log(`[Seeder] Starting to seed ${bookings.length} bookings...`);
  
  const collectionRef = db.collection('bookings');
  let batch = db.batch();
  let operationCount = 0;
  let batchCount = 0;

  for (let i = 0; i < bookings.length; i++) {
    const booking = bookings[i];
    const docRef = collectionRef.doc(booking.id);
    
    // Convert Date to Firestore Timestamp
    const firestoreBooking = {
      ...booking,
      dateTime: admin.firestore.Timestamp.fromDate(booking.dateTime)
    };
    
    batch.set(docRef, firestoreBooking);
    operationCount++;
    
    // Commit batch when we reach the limit or end of array
    if (operationCount === BATCH_SIZE || i === bookings.length - 1) {
      try {
        await batch.commit();
        batchCount++;
        console.log(`[Seeder] Batch ${batchCount} committed: ${operationCount} bookings written`);
        
        // Start new batch
        batch = db.batch();
        operationCount = 0;
      } catch (error) {
        console.error(`[Seeder] Failed to commit batch ${batchCount}:`, error.message);
        throw error;
      }
    }
  }
  
  console.log(`[Seeder] Successfully seeded ${bookings.length} bookings in ${batchCount} batches`);
}

/**
 * Generate and seed sales
 * @param {FirebaseFirestore.Firestore} db - Firestore instance
 * @param {Array} sales - Array of sales objects
 */
async function seedSales(db, sales) {
  console.log(`[Seeder] Starting to seed ${sales.length} sales...`);
  
  const collectionRef = db.collection('sales');
  let batch = db.batch();
  let operationCount = 0;
  let batchCount = 0;

  for (let i = 0; i < sales.length; i++) {
    const sale = sales[i];
    const docRef = collectionRef.doc(sale.id);
    
    const firestoreSale = {
      ...sale,
      timestamp: admin.firestore.Timestamp.fromDate(sale.timestamp)
    };
    
    batch.set(docRef, firestoreSale);
    operationCount++;
    
    if (operationCount === BATCH_SIZE || i === sales.length - 1) {
      await batch.commit();
      batchCount++;
      console.log(`[Seeder] Sales batch ${batchCount} committed: ${operationCount} sales written`);
      batch = db.batch();
      operationCount = 0;
    }
  }
  
  console.log(`[Seeder] Successfully seeded ${sales.length} sales`);
}

/**
 * Main execution function
 */
async function main() {
  console.log('========================================');
  console.log('   weWork Firestore Seeder');
  console.log('========================================\n');
  
  try {
    //  Initialize Firestore
    const db = initializeFirebase();
    
    //  Generate booking data
    console.log(`[Seeder] Generating ${DAYS_OF_DATA} days of booking data...`);
    const bookings = generateFutureBookings(DAYS_OF_DATA);  
    
    if (bookings.length === 0) {
      console.warn('[Seeder]   No bookings generated. Exiting.');
      process.exit(0);
    }
    
    // Seed to Firestore
    await seedBookings(db, bookings);
    
    // Generate and seed sales
    const sales = generateSalesFromBookings(bookings);
    await seedSales(db, sales);
    
    //  Success!
    console.log('\n========================================');
    console.log('    Seeding Complete!');
    console.log('========================================');
    console.log(`Total bookings: ${bookings.length}`);
    console.log(`Date range: ${MONTHS_OF_DATA} months`);
    console.log('Check Firebase Console to verify data.');
    console.log('\n');
    
    process.exit(0);
  } catch (error) {
    console.error('\n========================================');
    console.error('    Seeding Failed');
    console.error('========================================');
    console.error('Error:', error.message);
    console.error('\n');
    process.exit(1);
  }
}

// Run the seeder
main();