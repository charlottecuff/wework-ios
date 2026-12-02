/**
 * Delete all documents from a Firestore collection
 * Usage: node src/deleteCollection.js <collectionName>
 */

const admin = require('firebase-admin');

const BATCH_SIZE = 500;

function initializeFirebase() {
  try {
    const serviceAccount = require('../.secrets/serviceAccountKey.json');
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    console.log('[Delete] Firebase Admin initialized');
    return admin.firestore();
  } catch (error) {
    console.error('[Delete] Failed to initialize:', error.message);
    process.exit(1);
  }
}

async function deleteCollection(db, collectionName) {
  const collectionRef = db.collection(collectionName);
  const query = collectionRef.limit(BATCH_SIZE);

  return new Promise((resolve, reject) => {
    deleteQueryBatch(db, query, resolve, reject);
  });
}

async function deleteQueryBatch(db, query, resolve, reject) {
  try {
    const snapshot = await query.get();

    if (snapshot.size === 0) {
      resolve();
      return;
    }

    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
      batch.delete(doc.ref);
    });

    await batch.commit();
    console.log(`[Delete] Deleted ${snapshot.size} documents`);

    // Recurse until all deleted
    process.nextTick(() => {
      deleteQueryBatch(db, query, resolve, reject);
    });
  } catch (error) {
    reject(error);
  }
}

async function main() {
  const collectionName = process.argv[2];
  
  if (!collectionName) {
    console.error('Usage: node src/deleteCollection.js <collectionName>');
    console.error('Example: node src/deleteCollection.js sales');
    process.exit(1);
  }

  console.log(`[Delete] Deleting all documents from '${collectionName}' collection...`);
  
  const db = initializeFirebase();
  await deleteCollection(db, collectionName);
  
  console.log(`[Delete] ✓ All documents deleted from '${collectionName}'`);
  process.exit(0);
}

main();