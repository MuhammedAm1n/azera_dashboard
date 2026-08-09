import 'package:cloud_firestore/cloud_firestore.dart';

class WhatsappSettingsRepository {
  WhatsappSettingsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _db.collection('settings').doc('contact');

  Stream<String?> watchWhatsappNumber() {
    return _settingsDoc.snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return doc.data()?['whatsapp'] as String?;
    });
  }

  Future<void> saveWhatsappNumber(String number) async {
    await _settingsDoc.set(
      {'whatsapp': number, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }
}
