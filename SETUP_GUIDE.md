# ASHYAAE Setup Guide

## Project Information
- **Project ID**: ashyaae
- **Firebase Project**: ASHYAAE
- **API Key**: AIzaSyCVFI7cUQz491rgwJdXnVkeCDbjrunQZgU
- **Run Port**: 65514 (localhost:65514)
- **Owner Email**: sajad.vip56@gmail.com

---

## Step 1: Verify IAM Permissions

**Ensure your email (sajad.vip56@gmail.com) has the required permissions:**

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select project **ashyaae**
3. Navigate to **IAM & Admin** → **IAM**
4. Verify that sajad.vip56@gmail.com has at least one of these roles:
   - ✓ **Editor** (recommended for development)
   - ✓ **Owner**
   - ✓ **Billing Account Administrator** (to link billing)

**Link to Billing Account:**
- Go to **Billing** → **Billing Accounts**
- Ensure account **0103CE-EA7829-7A44E6** is active
- Verify that project **ashyaae** is linked to this account

---

## Step 2: Configure API Key

**Update the unrestricted API key for localhost development:**

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select project **ashyaae**
3. Navigate to **APIs & Services** → **Credentials**
4. Find and click on the API key starting with `AIzaSyDz...` (or the current one)
5. Under **Application restrictions**:
   - Select **None** (for localhost development)
6. Under **API restrictions**:
   - Enable **Identity Toolkit API**
   - Enable **Token Service API**
   - Enable **Cloud Firestore API**
7. Click **Save**

---

## Step 3: Configure OAuth 2.0 for Google Sign-In

### 3a: Set Up OAuth Consent Screen

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select project **ashyaae**
3. Navigate to **APIs & Services** → **OAuth consent screen**
4. Configure the consent screen:
   - **User Type**: External (for testing)
   - **App Name**: ASHYAAE
   - **Support Email**: sajad.vip56@gmail.com
   - **Scopes**: 
     - `email`
     - `profile`
     - `openid`
   - **Test Users**: Add sajad.vip56@gmail.com

### 3b: Create OAuth 2.0 Client ID

1. Navigate to **APIs & Services** → **Credentials**
2. Click **+ Create Credentials** → **OAuth 2.0 Client ID**
3. Select **Web application**
4. Configure:
   - **Name**: ASHYAAE Web Client
   - **Authorized JavaScript origins**:
     - `http://localhost`
     - `http://localhost:65514`
     - `http://127.0.0.1:65514`
   - **Authorized redirect URIs**:
     - `http://localhost:65514/`
     - `http://localhost:65514/__/auth/callback`
5. Copy the **Client ID** and update it in your app if needed

---

## Step 4: Enable Required APIs

Ensure these APIs are enabled in [Google Cloud Console](https://console.cloud.google.com):

1. Navigate to **APIs & Services** → **Enabled APIs & Services**
2. Click **+ Enable APIs and Services**
3. Search for and enable:
   - ✓ **Identity Toolkit API**
   - ✓ **Token Service API**
   - ✓ **Cloud Firestore API**
   - ✓ **Google+ API** (for Google Sign-In)

---

## Step 5: Configure Firestore

### 5a: Firestore Rules

Your firestore.rules file includes rules for:
- **Ads Collection**: Public read, authenticated create, admin/owner delete/update
- **Users Collection**: Private access (only self read/update)

The current rules are already configured correctly.

### 5b: Create Firestore Indexes

If you encounter errors about missing composite indexes when running the app:

1. Open [Firebase Console](https://console.firebase.google.com)
2. Select project **ashyaae**
3. Navigate to **Firestore Database** → **Indexes**
4. Follow the error messages in the browser console to create required indexes

Example indexes that might be needed:
- **Collection**: ads | **Fields**: ownerId (Asc), createdAt (Desc)
- **Collection**: ads | **Fields**: category (Asc), createdAt (Desc)

---

## Step 6: Run the Application

### Option 1: Using Batch File (Recommended for Windows)

Double-click `run_flutter.bat` in the project root. This will:
- Start Flutter in web mode on port 65514
- Render using canvaskit

### Option 2: Manual Command

Open command prompt in the project root and run:

```bash
flutter run -d chrome --web-port 65514 --web-renderer canvaskit
```

### Step 7: Test the Application

1. Open browser to **http://localhost:65514**
2. Try signing in with:
   - **Phone OTP**: Syrian phone number (09XXXXXXXX)
   - **Google Sign-In**: Click "Sign in with Google"
3. Monitor the **Browser Console** (F12 → Console) for errors
4. If you see Firestore index errors, create the required indexes (see Step 5b)

---

## Troubleshooting

### Issue: White Screen After Login

**Solution**: Check browser console for errors:
1. Press **F12** to open Developer Tools
2. Go to **Console** tab
3. Look for Firestore errors about missing indexes
4. Create the required indexes in Firebase Console

### Issue: Google Sign-In Not Working

**Check**:
1. Verify OAuth 2.0 Client ID is created and configured
2. Ensure localhost:65514 is in authorized origins
3. Check that Identity Toolkit API is enabled
4. Verify test user is added to OAuth consent screen

### Issue: Connection to Firebase Fails

**Check**:
1. Verify API key is configured correctly
2. Ensure Cloud Firestore API is enabled
3. Check firestore.rules for permission issues
4. Verify network connectivity

---

## Configuration Files Updated

- ✓ `.\run_flutter.bat` - Updated to port 65514
- ✓ `.\lib\firebase_options.dart` - Web configuration ready
- ✓ `.\firestore.rules` - Rules configured
- ✓ `.\pubspec.yaml` - All dependencies configured

## Notes

- This guide assumes development environment only
- For production, use proper API key restrictions
- Keep sensitive credentials out of version control
- Update firebaseConfig as needed for different environments
