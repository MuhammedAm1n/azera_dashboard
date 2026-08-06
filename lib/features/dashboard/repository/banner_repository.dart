import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class BannerRepository {
  BannerRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _db.collection('settings').doc('home');

  /// Returns the current home banner URL, or null if not set.
  Stream<String?> watchBannerUrl() {
    return _settingsDoc.snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return doc.data()?['bannerUrl'] as String?;
    });
  }

  /// Uploads [imageBytes] to Firebase Storage and writes the download URL
  /// to Firestore settings/home → bannerUrl.
  Future<String> uploadAndSaveBanner(Uint8List imageBytes, String extension) async {
    final fileName = 'home_banner_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final ref = FirebaseStorage.instance.ref('banners/$fileName');

    await ref.putData(
      imageBytes,
      SettableMetadata(contentType: extension == 'png' ? 'image/png' : 'image/jpeg'),
    );

    final url = await ref.getDownloadURL();

    await _settingsDoc.set(
      {'bannerUrl': url, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );

    return url;
  }

  /// Resets the banner back to the default asset (removes the Firestore entry).
  Future<void> resetBanner() async {
    await _settingsDoc.set(
      {'bannerUrl': null, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }
}
