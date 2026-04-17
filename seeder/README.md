# weWork Firestore Seeder

Generates and seeds realistic booking data to Firestore for the WeWork application. Creates booking records from the last 12 months showing peak times, party sizes, and spending patterns to support ML training for my buisness analytics app feature.

## What It Does

- Generates **12 months** of historical booking data 
- Creates **realistic patterns**:
  - Lunch peak: 12-2pm (35% of weekday bookings)
  - Dinner peak: 6-9pm (40% of all bookings)
  - Weekend vs weekday distribution
  - Weighted party sizes (2-4 people most common)
  - Spend per head varies by time slot (dinner > lunch > breakfast)
- Includes **edge cases**: 5% no-shows, 3% cancellations
- Writes to Firestore in **batches** (500 operations per batch for performance)

##  Setup
using docker-compose up 
### Prerequisites

- using docker image 
- Firebase project with Firestore enabled
- Firebase Admin SDK service account credentials

### 1. Get Firebase Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your weWork project
3. Click → **Project Settings** → **Service Accounts** tab
4. Click **"Generate New Private Key"** button
5. Download the JSON file
6. Create `.secrets` folder in this directory:
   ```bash
   mkdir .secrets