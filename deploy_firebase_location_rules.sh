#!/bin/bash

echo "🔥 Deploying Firebase Location-Based Matching Configuration..."
echo

echo "📋 Step 1: Deploying Firestore Rules..."
firebase deploy --only firestore:rules
if [ $? -ne 0 ]; then
    echo "❌ Error deploying Firestore rules"
    exit 1
fi

echo
echo "📊 Step 2: Deploying Firestore Indexes..."
firebase deploy --only firestore:indexes
if [ $? -ne 0 ]; then
    echo "❌ Error deploying Firestore indexes"
    exit 1
fi

echo
echo "✅ Firebase configuration deployed successfully!"
echo
echo "📝 Next steps:"
echo "1. Test the location-based matching functionality"
echo "2. Monitor Firestore usage in the Firebase Console"
echo "3. Check that the new indexes are building properly"
echo
