import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Authentication methods
  static Future<UserCredential?> signInAnonymously() async {
    try {
      return await _auth.signInAnonymously();
    } catch (e) {
      print('Error signing in anonymously: $e');
      return null;
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Fraud number checking methods
  static Future<bool> checkFraudNumber(String phoneNumber) async {
    try {
      print('FirebaseService: Checking fraud number: $phoneNumber');
      
      // First try to get by document ID (phone number)
      final doc = await _firestore
          .collection('fraud_numbers')
          .doc(phoneNumber)
          .get();
      
      print('FirebaseService: Document exists: ${doc.exists}');
      if (doc.exists) {
        print('FirebaseService: Document data: ${doc.data()}');
      }
      
      if (doc.exists && doc.data()?['is_fraud'] == true) {
        print('FirebaseService: Found fraud by document ID');
        return true;
      }
      
      // If not found by ID, try querying by phone_number field
      print('FirebaseService: Trying query by phone_number field');
      final querySnapshot = await _firestore
          .collection('fraud_numbers')
          .where('phone_number', isEqualTo: phoneNumber)
          .limit(1)
          .get();
      
      print('FirebaseService: Query results: ${querySnapshot.docs.length} documents');
      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        print('FirebaseService: Query data: $data');
        return data['is_fraud'] == true;
      }
      
      print('FirebaseService: No fraud found');
      return false;
    } catch (e) {
      print('FirebaseService: Error checking fraud number: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getFraudNumberDetails(String phoneNumber) async {
    try {
      print('FirebaseService: Getting fraud details for: $phoneNumber');
      
      // First try to get by document ID
      final doc = await _firestore
          .collection('fraud_numbers')
          .doc(phoneNumber)
          .get();
      
      if (doc.exists) {
        final data = doc.data();
        print('FirebaseService: Found details by document ID: $data');
        return data;
      }
      
      // If not found by ID, try querying by phone_number field
      print('FirebaseService: Trying query for details by phone_number field');
      final querySnapshot = await _firestore
          .collection('fraud_numbers')
          .where('phone_number', isEqualTo: phoneNumber)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        print('FirebaseService: Found details by query: $data');
        return data;
      }
      
      print('FirebaseService: No details found');
      return null;
    } catch (e) {
      print('FirebaseService: Error getting fraud details: $e');
      return null;
    }
  }

  // Report fraud methods
  static Future<bool> reportFraud({
    required String phoneNumber,
    required String scamType,
    String? description,
  }) async {
    try {
      final user = getCurrentUser();
      if (user == null) {
        // Sign in anonymously if no user
        final credential = await signInAnonymously();
        if (credential == null) return false;
      }

      final reportData = {
        'phone_number': phoneNumber,
        'scam_type': scamType,
        'description': description ?? '',
        'reported_by': getCurrentUser()?.uid ?? 'anonymous',
        'reported_at': FieldValue.serverTimestamp(),
        'status': 'pending',
      };

      // Add to reports collection
      await _firestore.collection('fraud_reports').add(reportData);

      // Update fraud numbers collection
      await _firestore.collection('fraud_numbers').doc(phoneNumber).set({
        'phone_number': phoneNumber,
        'is_fraud': true,
        'reports_count': FieldValue.increment(1),
        'last_reported': FieldValue.serverTimestamp(),
        'scam_types': FieldValue.arrayUnion([scamType]),
      }, SetOptions(merge: true));

      // Log analytics event
      try {
        await _analytics.logEvent(
          name: 'fraud_reported',
          parameters: {
            'phone_number': phoneNumber,
            'scam_type': scamType,
          },
        );
      } catch (e) {
        print('FirebaseService: Analytics error (fraud_reported): $e');
        // Don't throw error, just log it
      }

      return true;
    } catch (e) {
      print('Error reporting fraud: $e');
      return false;
    }
  }

  // Get fraud statistics
  static Future<Map<String, dynamic>> getFraudStatistics() async {
    try {
      final fraudNumbersSnapshot = await _firestore
          .collection('fraud_numbers')
          .get();
      
      final reportsSnapshot = await _firestore
          .collection('fraud_reports')
          .get();

      return {
        'total_fraud_numbers': fraudNumbersSnapshot.docs.length,
        'total_reports': reportsSnapshot.docs.length,
        'recent_reports': reportsSnapshot.docs
            .where((doc) => doc.data()['reported_at'] != null)
            .length,
      };
    } catch (e) {
      print('Error getting fraud statistics: $e');
      return {
        'total_fraud_numbers': 0,
        'total_reports': 0,
        'recent_reports': 0,
      };
    }
  }

  // Get recent fraud reports
  static Stream<QuerySnapshot> getRecentFraudReports() {
    return _firestore
        .collection('fraud_reports')
        .orderBy('reported_at', descending: true)
        .limit(10)
        .snapshots();
  }

  // Push notifications setup
  static Future<void> setupPushNotifications() async {
    try {
      // Request permission
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('User granted permission');
        
        // Get FCM token
        String? token = await _messaging.getToken();
        if (token != null) {
          print('FCM Token: $token');
          
          // Save token to Firestore for the current user
          final user = getCurrentUser();
          if (user != null) {
            await _firestore
                .collection('users')
                .doc(user.uid)
                .set({
              'fcm_token': token,
              'last_updated': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
        }
      }
    } catch (e) {
      print('Error setting up push notifications: $e');
    }
  }

  // Analytics methods
  static Future<void> logFraudCheck(String phoneNumber, bool isFraud) async {
    try {
      await _analytics.logEvent(
        name: 'fraud_number_checked',
        parameters: {
          'phone_number': phoneNumber,
          'is_fraud': isFraud,
        },
      );
    } catch (e) {
      print('FirebaseService: Analytics error (logFraudCheck): $e');
      // Don't throw error, just log it
    }
  }

  static Future<void> logAppOpen() async {
    try {
      await _analytics.logAppOpen();
    } catch (e) {
      print('FirebaseService: Analytics error (logAppOpen): $e');
      // Don't throw error, just log it
    }
  }
}

