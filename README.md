# weWork: Workforce Management App (iOS)

An iOS app for hospitality businesses to manage their staff: rotas, location-checked clock-in, Face ID-protected payslips, sales tracking and machine-learning forecasts of how busy the business will be.

Built in Swift and SwiftUI for iOS coursework (module ITEC31041, BSc Mathematics and Computer Science, Nottingham Trent University, 2026). All code is my own work.

> University coursework published as a portfolio piece. All data in the app is generated test data.

---

## Features

### For employees
- **Rota:** view upcoming shifts week by week
- **QR-code clock-in,** shown only when the phone is within **100 m of the workplace** (a geofence check using Core Location)
- **Payslips:** view payslips and export them as PDFs, protected by **Face ID / Touch ID**

### For managers
- **Role-based interface:** managers get extra tabs for running the business
- **Team management:** add employees and their details
- **Rota management:** create and edit shifts
- **Sales and bookings:** record sales and view booking insights
- **Forecasting:** **Core ML** models trained in Create ML predict **booking demand**, **party size** and **revenue** for a given day and time, to help plan staffing

### Multi-company
Records are scoped by **company ID**, so each business only sees its own employees, shifts and sales.

---

## Security and privacy

| Control | Implementation |
|---|---|
| **Authentication** | Firebase Authentication, with employees looked up by employee number |
| **Biometric protection** | Payslips require Face ID / Touch ID (LocalAuthentication framework) |
| **Sensitive fields** | National Insurance numbers and bank details are hashed with SHA-256 (CryptoKit) before storage |
| **Location checks** | Clock-in is only offered on site (100 m geofence) |
| **Role-based access** | Manager-only screens are hidden from employees |
| **Data separation** | Records are scoped to a company ID |
| **Secrets** | The Firebase Admin key used by the data seeder is kept out of Git |
| **Privacy in logs** | Removed debug logging that printed full database documents (email, role, employee number) |

### Misconfiguration found and fixed
Before publishing this repository, I reviewed the Firestore security rules. They only required `request.auth != null`, but the app enables **anonymous sign-in**, so anyone with the public Firebase config could sign in anonymously and read or modify every collection. Since the coursework is finished, I **locked the database** (`allow read, write: if false`) and then confirmed with a test that an anonymously signed-in user is now denied. This is a common real-world Firebase misconfiguration: authentication alone is not authorisation.

### What I'd improve next
Reviewing my own design with a security mindset:
- **Unsalted hashes of low-entropy data:** NI numbers and sort codes follow fixed formats, so there are few enough possibilities to brute-force an unsalted SHA-256 hash. Hashing also means payroll can't read the real values back. A better design would **encrypt** these fields with a key held in a key-management service, or keep them only in a dedicated payroll system.
- **Server-side enforcement:** hiding manager screens in the app isn't enough on its own. Firestore security rules should enforce roles and company separation on the server, so a modified app can't read another company's data.
- **Client-side geofencing can be spoofed** with fake GPS. A production system would verify location or QR codes server-side.

---

## Tech stack

Swift · SwiftUI · UIKit · Firebase (Authentication, Cloud Firestore) · Core ML and Create ML · Core Location · LocalAuthentication · CryptoKit · PDFKit · Node.js (test-data seeder)

## Project structure

```
weWork/
├── weWork.xcodeproj
└── weWork/
    ├── Models/     # Employee, Shift, Booking, Sales, Payslip
    ├── Managers/   # shifts, team, bookings, sales, payslips and PDFs, location, biometrics, ML predictor
    └── Views/      # employee and manager screens, reusable components
seeder/             # Node.js script that fills Firestore with realistic test data
*.mlproj, *.mlmodel # Create ML projects and trained models
```

## Running it

1. Create a Firebase project with Authentication and Cloud Firestore, and replace `weWork/weWork/GoogleService-Info.plist` with your own.
2. Optionally seed test data: put a Firebase service-account key in `seeder/.secrets/` (never commit it) and run the seeder.
3. Open `weWork/weWork.xcodeproj` in Xcode, then build and run.

---

**Charlotte Cuff**, BSc Mathematics and Computer Science (2:1), Nottingham Trent University
[Portfolio](https://charlottecuff.github.io) · [LinkedIn](https://www.linkedin.com/in/charlotte-a-cuff)
