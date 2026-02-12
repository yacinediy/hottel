const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendPushNotification = onDocumentCreated(
    "messages/{messageId}",
    async (event) => {
        const data = event.data?.data();

        if (!data || !data.userEmail || !data.message) {
            return;
        }

        const userEmail = data.userEmail;

        // Get user FCM token
        const userDoc = await admin
            .firestore()
            .collection("users")
            .doc(userEmail)
            .get();

        if (!userDoc.exists) {
            console.log("User not found:", userEmail);
            return;
        }

        const fcmToken = userDoc.data().fcmToken;
        if (!fcmToken) {
            console.log("No FCM token for:", userEmail);
            return;
        }

        const payload = {
            notification: {
                title: "Reservation Update",
                body: data.message,
            },
            android: {
                priority: "high",
            },
            token: fcmToken,
        };

        await admin.messaging().send(payload);
    }
);
