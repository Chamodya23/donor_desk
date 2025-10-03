@echo off
echo 🔥 Deploying Firebase Location-Based Matching Configuration...
echo.

echo 📋 Step 1: Deploying Firestore Rules...
firebase deploy --only firestore:rules
if %errorlevel% neq 0 (
    echo ❌ Error deploying Firestore rules
    pause
    exit /b 1
)

echo.
echo 📊 Step 2: Deploying Firestore Indexes...
firebase deploy --only firestore:indexes
if %errorlevel% neq 0 (
    echo ❌ Error deploying Firestore indexes
    echo.
    echo 🔧 Alternative: Create the index manually in Firebase Console
    echo 1. Go to: https://console.firebase.google.com/project/donordeskapp/firestore/indexes
    echo 2. Click "Create Index"
    echo 3. Collection: user_locations
    echo 4. Fields: userId (Ascending), isDefault (Descending), createdAt (Descending)
    echo 5. Click "Create"
    echo.
    pause
    exit /b 1
)

echo.
echo ✅ Firebase configuration deployed successfully!
echo.
echo 📝 Next steps:
echo 1. Wait for indexes to finish building (may take 2-5 minutes)
echo 2. Test the location-based matching functionality
echo 3. Monitor Firestore usage in the Firebase Console
echo.
echo 🔍 Check index status at: https://console.firebase.google.com/project/donordeskapp/firestore/indexes
echo.
pause
