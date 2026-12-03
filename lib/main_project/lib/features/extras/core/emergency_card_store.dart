import 'package:cloud_firestore/cloud_firestore.dart'; // FIREBASE
import 'package:firebase_auth/firebase_auth.dart'; // FIREBASE
import 'package:flutter_bloc/flutter_bloc.dart';

class EmergencyContact {
  final String name;
  final String relation;
  final String phone;
  const EmergencyContact(this.name, this.relation, this.phone);

  Map<String, dynamic> toJson() => {
        'name': name,
        'relation': relation,
        'phone': phone,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        (json['name'] ?? '').toString(),
        (json['relation'] ?? '').toString(),
        (json['phone'] ?? '').toString(),
      );
}

class EmergencyCardState {
  const EmergencyCardState({
    this.bloodType = 'Not set',
    this.showOnLockScreen = false,
    this.lastUpdated = 'Not updated',
    this.contacts = const [],
  });

  final String bloodType;
  final bool showOnLockScreen;
  final String lastUpdated;
  final List<EmergencyContact> contacts;
}

class EmergencyCardStore extends Cubit<EmergencyCardState> {
  EmergencyCardStore._() : super(const EmergencyCardState());
  static final EmergencyCardStore instance = EmergencyCardStore._();

  String? _account;

  String get bloodType => state.bloodType;
  bool get showOnLockScreen => state.showOnLockScreen;
  String get lastUpdated => state.lastUpdated;
  List<EmergencyContact> get contacts => state.contacts;

  // FIREBASE: patients/{uid}/emergency/card
  DocumentReference<Map<String, dynamic>>? get _ref {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null
        ? null
        : FirebaseFirestore.instance
            .collection('patients')
            .doc(uid)
            .collection('emergency')
            .doc('card');
  }

  Future<void> loadFor(String email) async {
    final account = email.trim().toLowerCase();
    _account = account;
    final snap = await _ref?.get(); // FIREBASE (was SharedPreferences)
    final raw = snap?.data();
    if (_account != account) return;
    if (raw == null) {
      emit(const EmergencyCardState());
      return;
    }
    try {
      final value = raw; // FIREBASE
      final contactData = (value['contacts'] as List?) ?? const [];
      emit(EmergencyCardState(
        bloodType: (value['bloodType'] ?? 'Not set').toString(),
        showOnLockScreen: value['showOnLockScreen'] == true,
        lastUpdated: (value['lastUpdated'] ?? 'Not updated').toString(),
        contacts: List.unmodifiable(contactData.map((element) =>
            EmergencyContact.fromJson(
                Map<String, dynamic>.from(element as Map)))),
      ));
    } catch (_) {
      emit(const EmergencyCardState());
    }
  }

  Future<void> save({
    required String bloodType,
    required bool showOnLockScreen,
    required List<EmergencyContact> contacts,
  }) async {
    final date = DateTime.now();
    final updated = '${date.day}/${date.month}/${date.year}';
    final next = EmergencyCardState(
      bloodType: bloodType,
      showOnLockScreen: showOnLockScreen,
      lastUpdated: updated,
      contacts: List.unmodifiable(contacts),
    );
    emit(next);
    final account = _account;
    if (account == null) return;
    final payload = {
      'bloodType': next.bloodType,
      'showOnLockScreen': next.showOnLockScreen,
      'lastUpdated': next.lastUpdated,
      'contacts': next.contacts.map((contact) => contact.toJson()).toList(),
    };
    await _ref?.set(payload); // FIREBASE (was SharedPreferences)
  }

  void clearSession() {
    _account = null;
    emit(const EmergencyCardState());
  }
}
