import 'package:flutter/foundation.dart';
import '../models/prescription.dart';
import '../repositories/prescription_repository.dart';
import 'doctor_provider.dart';

class PrescriptionProvider extends ChangeNotifier {
  final PrescriptionRepository _prescriptionRepository;
  bool _isDisposed = false;
  String? _currentUserUid;
  DoctorProvider? _doctorProvider;

  List<Prescription> _prescriptions = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  PrescriptionProvider({required PrescriptionRepository prescriptionRepository})
      : _prescriptionRepository = prescriptionRepository;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// Set the current user's UID — must be called after authentication.
  void setCurrentUserUid(String? uid) {
    if (_currentUserUid != uid) {
      _currentUserUid = uid;
      if (uid != null) {
        _loadPrescriptions();
      } else {
        _prescriptions.clear();
        _safeNotifyListeners();
      }
    }
  }

  /// Load prescriptions with offline-first strategy.
  Future<void> _loadPrescriptions() async {
    _isLoading = true;
    _safeNotifyListeners();

    try {
      // 1. Try loading from Hive cache first
      final cached = _prescriptionRepository.getCachedPrescriptions();
      if (cached.isNotEmpty) {
        _prescriptions = cached;
        _safeNotifyListeners();
      }

      // 2. Refresh from Firestore
      if (_currentUserUid != null) {
        final firestorePrescriptions = await _prescriptionRepository
            .fetchAndCachePrescriptions(_currentUserUid!);
        if (firestorePrescriptions.isNotEmpty) {
          _prescriptions = firestorePrescriptions;
        }
      }
    } catch (e) {
      debugPrint('Error loading prescriptions: $e');
      // Intentionally leaving _prescriptions empty on failure
      // rather than showing fake mock data.
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  String _selectedType = 'All';
  List<Prescription> get prescriptions => _selectedType == 'All'
      ? _prescriptions
      : _prescriptions.where((p) => p.type == _selectedType).toList();

  String get selectedType => _selectedType;

  void setSelectedType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void setDoctorProvider(DoctorProvider doctorProvider) {
    _doctorProvider = doctorProvider;
  }

  String getDoctorImage(String doctorName) {
    if (_doctorProvider == null) return 'assets/images/doctors/default.jpg';

    final doctor = _doctorProvider!.doctors.firstWhere(
      (d) => d.name == doctorName,
      orElse: () => _doctorProvider!.doctors.first,
    );
    return doctor.imageUrl;
  }

  List<String> get availableTypes {
    final types = _prescriptions.map((p) => p.type).toSet().toList();
    types.insert(0, 'All');
    return types;
  }

  Future<void> addPrescription(Prescription prescription) async {
    try {
      await _prescriptionRepository.addPrescription(
          prescription, _prescriptions);
      _safeNotifyListeners();
    } catch (e) {
      debugPrint('Error adding prescription: $e');
    }
  }

  /// Force refresh prescriptions from Firestore.
  Future<void> refreshPrescriptions() async {
    if (_currentUserUid == null) return;
    _isLoading = true;
    _safeNotifyListeners();
    try {
      final prescriptions = await _prescriptionRepository
          .fetchAndCachePrescriptions(_currentUserUid!);
      _prescriptions = prescriptions;
    } catch (e) {
      debugPrint('Error refreshing prescriptions: $e');
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }
}
