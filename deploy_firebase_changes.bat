@echo off
echo ========================================
echo Firebase Real-Time Setup Deployment
echo ========================================
echo.

echo Step 1: Deploying Firestore Indexes...
firebase deploy --only firestore:indexes
if %errorlevel% neq 0 (
    echo ERROR: Failed to deploy Firestore indexes
    pause
    exit /b 1
)
echo ✅ Firestore indexes deployed successfully
echo.

echo Step 2: Deploying Firestore Security Rules...
firebase deploy --only firestore:rules
if %errorlevel% neq 0 (
    echo ERROR: Failed to deploy Firestore rules
    pause
    exit /b 1
)
echo ✅ Firestore rules deployed successfully
echo.

echo ========================================
echo 🎉 Firebase Real-Time Setup Complete!
echo ========================================
echo.
echo Your DonorDesk app now supports:
echo ✅ Real-time notifications
echo ✅ Live status updates
echo ✅ Enhanced security rules
echo ✅ Optimized database indexes
echo.
echo You can now test the real-time features in your app!
echo.
pause
