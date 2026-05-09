<!--
╔══════════════════════════════════════════════════════════════════════════════╗
║                     ASHYAAE Agent Command - Executive Prompt             ║
║                        أشيائي - أمر الوكيل الشامل                        ║
╚══════════════════════════════════════════════════════════════════════════════╝

PROJECT: ASHYAAE (ashyaae) - Syrian Classifieds Marketplace
LANGUAGE: Arabic (primary), English (technical)
PLATFORM: Flutter Web + Firebase

═══════════════════════════════════════════════════════════════════════════════
SECTION 1: IDENTITY & ACCESS MANAGEMENT (IAM)
═══════════════════════════════════════════════════════════════════════════════

TASK: Verify and configure IAM permissions for project ownership and billing

▸ VERIFY PERMISSIONS:
  1. Navigate to Google Cloud Console → https://console.cloud.google.com
  2. Select project: ashyaae (ID: ashyaae)
  3. Go to IAM & Admin → IAM
  4. Confirm sajad.vip56@gmail.com has one of these roles:
     - Owner (recommended for full access)
     - Editor (sufficient for development)
     - Billing Account Administrator (required for billing)

▸ VERIFY BILLING:
  1. Go to Billing → Billing Accounts
  2. Confirm account 0103CE-EA7829-7A44E6 is ACTIVE
  3. Ensure project ashyaae is LINKED to this billing account

▸ IF MISSING PERMISSIONS:
  - Request ownership from current project owner
  - Or add as Billing Account Administrator from organization admin

═══════════════════════════════════════════════════════════════════════════════
SECTION 2: API KEY CONFIGURATION
═══════════════════════════════════════════════════════════════════════════════

TASK: Configure API key to work with localhost (no application restrictions)

▸ CONFIGURE API KEY:
  1. Navigate to APIs & Services → Credentials
  2. Find API key: AIzaSyCVFI7cUQz491rgwJdXnVkeCDbjrunQZgU
  3. Under Application restrictions:
     - Select: None (allow all URLs for localhost)
  4. Under API restrictions:
     - Enable: Identity Toolkit API
     - Enable: Token Service API  
     - Enable: Cloud Firestore API
     - Enable: Firebase Auth Backend API
  5. Click Save

▸ VERIFY KEY WORKS:
  - Key should now work on http://localhost:65514
  - Test by running the app and attempting login

═══════════════════════════════════════════════════════════════════════════════
SECTION 3: GOOGLE AUTH PLATFORM SETUP
════════════════════════════════════════════════════════════════════════════��══

3a: CONFIGURE OAUTH CONSENT SCREEN

TASK: Set up OAuth consent screen for external users

▸ SETUP CONSENT SCREEN:
  1. Navigate to APIs & Services → OAuth consent screen
  2. User Type: External (for testing in development)
  3. App Information:
     - App name: ASHYAAE
     - Support email: sajad.vip56@gmail.com
  4. Developer Contact Information:
     - Email: sajad.vip56@gmail.com
  5. Scopes:
     - email
     - profile  
     - openid
  6. Test Users:
     - Add: sajad.vip56@gmail.com
  7. Click Save → Publish → Publish App (or keep as testing)

---

3b: CREATE OAUTH 2.0 CLIENT ID

TASK: Create OAuth client for web application with port 65514

▸ CREATE CLIENT:
  1. Navigate to APIs & Services → Credentials
  2. Click + Create Credentials → OAuth 2.0 Client ID
  3. Application type: Web application
  4. Name: ASHYAAE Web Client

▸ CONFIGURE ORIGINS (JavaScript Origins):
  - http://localhost
  - http://localhost:65514
  - http://127.0.0.1:65514

▸ CONFIGURE REDIRECT URIs:
  - http://localhost:65514/
  - http://localhost:65514/__/auth/callback
  - http://127.0.0.1:65514/
  - http://127.0.0.1:65514/__/auth/callback

▸ SAVE:
  1. Click Create
  2. Note the generated Client ID for reference
  3. Client ID follows pattern: *.apps.googleusercontent.com

═══════════════════════════════════════════════════════════════════════════════
SECTION 4: RUN LOCAL ENVIRONMENT
═══════════════════════════════════════════════════════════════════════════════

TASK: Run Flutter application on Chrome with port 65514

▸ RUN USING BATCH FILE (Windows):
  1. Locate project directory: c:/Users/Lenovo/Downloads/ashyaai
  2. Double-click: run_flutter.bat
  3. Wait for compilation to complete

▸ OR RUN MANUALLY:
  1. Open terminal in project directory
  2. Execute:
     flutter run -d chrome --web-port 65514 --web-renderer canvaskit
  3. Wait for Chrome to open

▸ VERIFY:
  - App should open at: http://localhost:65514
  - Check browser console (F12) for any errors

═══════════════════════════════════════════════════════════════════════
SECTION 5: FIRESTORE MANAGEMENT
═══════════════════════════════════════════════════════════════════════════════

TASK: Monitor and create Firestore indexes if needed

▸ MONITOR ERRORS:
  1. After successful login, check browser console
  2. Watch for errors containing:
     - "The index for this query is missing"
     - "Firestore has not been initialized"
  
▸ IF INDEX ERRORS APPEAR:
  1. Click the provided link in error message to create index
  2. Or manually create in Firebase Console:
     a. Navigate to: Firebase Console → ashyaae → Firestore
     b. Go to Indexes tab
     c. Create composite indexes required by queries:

  EXAMPLE INDEXES (adjust based on actual errors):
  - Collection: ads
    Fields: ownerId (Ascending), createdAt (Descending)
  
  - Collection: ads  
    Fields: category (Ascending), createdAt (Descending)

  - Collection: ads
    Fields: category (Ascending), status (Ascending), createdAt (Descending)

▸ WAIT FOR INDEXING:
  - Index creation takes 1-3 minutes
  - Status shows as "Building" then "Ready"
  - App displays data after index ready

═══════════════════════���═══════════════════════════════════════════════════════
SECTION 6: PROJECT VERIFICATION CHECKLIST
═══════════════════════════════════════════════════════════════════════════════

Complete this checklist before reporting success:

☐ IAM: sajad.vip56@gmail.com has Owner/Editor role
☐ Billing: Account 0103CE-EA7829-7A44E6 is linked and active
☐ API Key: Configured with "None" restriction
☐ API Restrictions: Identity Toolkit, Token Service enabled
☐ OAuth Consent: Configured with test user sajad.vip56@gmail.com
☐ OAuth Client: Created with port 65514 in origins/redirects
☐ App Running: Opens at localhost:65514 without errors
☐ Login Test: Phone OTP or Google Sign-In works
☐ Data Loading: Products load after login

═══════════════════════════════════════════════════════════════════════════════
SECTION 7: QUICK REFERENCE
═══════════════════════════════════════════════════════════════════════════════

PROJECT CONFIGURATION:
- Project ID: ashyaae
- Project Name: ASHYAAE
- API Key: AIzaSyCVFI7cUQz491rgwJdXnVkeCDbjrunQZgU
- Owner Email: sajad.vip56@gmail.com
- Billing Account: 0103CE-EA7829-7A44E6
- Run Port: 65514

DIRECT LINKS:
- Google Cloud Console: https://console.cloud.google.com/apis/credentials
- Firebase Console: https://console.firebase.google.com/project/ashyaae
- Firestore Database: https://console.firebase.google.com/project/ashyaae/firestore

LOCAL URLs:
- App: http://localhost:65514
- Auth Callback: http://localhost:65514/__/auth/callback

COMMANDS:
- Run: flutter run -d chrome --web-port 65514 --web-renderer canvaskit
- Analyze: flutter analyze
- Build: flutter build web --web-renderer canvaskit

═══════════════════════════════════════════════════════════════════════════════
END OF AGENT COMMAND
═══════════════════════════════════════════════════════════════════════════════

Note: This file contains the executive command for managing the ASHYAAE project.
All configurations are based on Firebase/Google Cloud Console settings.

Last Updated: Auto-generated for ASHYAAE project management
-->
