// Firebase options for the AzEra Dashboard (web-only).
// Shares the same Firebase project as the mobile app (az-era).
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCqiA9a8ORfsqGOreC6i673WpvOGpcfASo',
    appId: '1:42849417540:web:bae7d217836907b316bf11',
    messagingSenderId: '42849417540',
    projectId: 'az-era',
    authDomain: 'az-era.firebaseapp.com',
    storageBucket: 'az-era.firebasestorage.app',
  );
}
