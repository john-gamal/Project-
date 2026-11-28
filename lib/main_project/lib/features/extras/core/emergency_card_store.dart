import 'package:flutter/foundation.dart';

class EmergencyContact {
  final String name;
  final String relation;
  final String phone;
  const EmergencyContact(this.name, this.relation, this.phone);
}

/// Simple shared state so Edit card, Emergency card and Lock screen stay in sync.
/// Later you can replace it with a Cubit / repository.
class EmergencyCardStore extends ChangeNotifier {
  EmergencyCardStore._();
  static final EmergencyCardStore instance = EmergencyCardStore._();

  String bloodType = 'O+';
  bool showOnLockScreen = true;
  String lastUpdated = '24 Oct 2026';
  List<EmergencyContact> contacts = [
    const EmergencyContact('Ahmed Combs', 'Brother', '+20 100 000 0000'),
    const EmergencyContact('Mona Ayman', 'Mother', '+20 100 000 0001'),
  ];

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  void save({
    required String bloodType,
    required bool showOnLockScreen,
    required List<EmergencyContact> contacts,
  }) {
    this.bloodType = bloodType;
    this.showOnLockScreen = showOnLockScreen;
    this.contacts = List.of(contacts);
    final d = DateTime.now();
    lastUpdated = '${d.day} ${_months[d.month - 1]} ${d.year}';
    notifyListeners();
  }
}
