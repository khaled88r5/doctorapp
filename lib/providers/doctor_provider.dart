import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/doctor.dart';
import '../repositories/doctor_repository.dart';

class DoctorProvider extends ChangeNotifier {
  String _selectedSpecialty = AppConstants.defaultSpecialty;
  String _searchQuery = '';
  String _selectedLocation = '';
  double _minRating = 0.0;

  final List<String> _specialties = const [
    'All',
    'Cardiologist',
    'Neurologist',
    'Ophthalmologist',
    'Dentist',
  ];

  List<String> get specialties => _specialties;
  String get selectedSpecialty => _selectedSpecialty;
  String get selectedLocation => _selectedLocation;
  double get minRating => _minRating;

  List<String> get locations {
    final locationSet = <String>{};
    for (final doctor in _doctors) {
      locationSet.add(doctor.location);
    }
    return locationSet.toList()..sort();
  }

  List<Doctor> get doctors => _doctors;

  List<Doctor> get filteredDoctors {
    return _doctors.where((doctor) {
      // Search filter
      final matchesSearch = _searchQuery.isEmpty ||
          doctor.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doctor.specialty.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doctor.location.toLowerCase().contains(_searchQuery.toLowerCase());

      // Specialty filter
      final matchesSpecialty =
          _selectedSpecialty == 'All' || doctor.specialty == _selectedSpecialty;

      // Location filter
      final matchesLocation =
          _selectedLocation.isEmpty || doctor.location == _selectedLocation;

      // Rating filter
      final matchesRating = doctor.rating >= _minRating;

      return matchesSearch &&
          matchesSpecialty &&
          matchesLocation &&
          matchesRating;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedSpecialty(String specialty) {
    _selectedSpecialty = specialty;
    notifyListeners();
  }

  void setSelectedLocation(String location) {
    _selectedLocation = location;
    notifyListeners();
  }

  void setMinRating(double rating) {
    _minRating = rating;
    notifyListeners();
  }

  void clearFilters() {
    _selectedSpecialty = AppConstants.defaultSpecialty;
    _selectedLocation = '';
    _minRating = 0.0;
    notifyListeners();
  }

  Future<void> saveUserPreferences() async {
    try {
      final box = Hive.box(AppConstants.preferencesBox);
      await box.put('selectedSpecialty', _selectedSpecialty);
      await box.put('selectedLocation', _selectedLocation);
      await box.put('minRating', _minRating);
    } catch (e) {
      debugPrint('Error saving user preferences: $e');
    }
  }

  Future<void> loadUserPreferences() async {
    try {
      final box = Hive.box(AppConstants.preferencesBox);
      _selectedSpecialty = box.get(
        'selectedSpecialty',
        defaultValue: AppConstants.defaultSpecialty,
      );
      _selectedLocation = box.get('selectedLocation', defaultValue: '');
      _minRating = box.get('minRating', defaultValue: 0.0);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user preferences: $e');
    }
  }

  final DoctorRepository _doctorRepository;
  List<Doctor> _doctors = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  DoctorProvider({required DoctorRepository doctorRepository})
      : _doctorRepository = doctorRepository {
    _loadDoctors();
  }

  /// Load doctors with offline-first strategy:
  Future<void> _loadDoctors() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Try loading from Hive cache first for instant display
      final cached = _doctorRepository.getCachedDoctors();
      if (cached.isNotEmpty) {
        _doctors = cached;
        notifyListeners();
      }

      // 2. Refresh from Firestore
      final firestoreDoctors = await _doctorRepository.fetchAndCacheDoctors();
      if (firestoreDoctors.isNotEmpty) {
        _doctors = firestoreDoctors;
      }
    } catch (e) {
      debugPrint('Error loading doctors: $e');
      // Intentionally leaving _doctors empty on failure
      // rather than showing fake mock data.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Force refresh doctors from Firestore.
  Future<void> refreshDoctors() async {
    _isLoading = true;
    notifyListeners();
    try {
      final doctors = await _doctorRepository.fetchAndCacheDoctors();
      if (doctors.isNotEmpty) {
        _doctors = doctors;
      }
    } catch (e) {
      debugPrint('Error refreshing doctors: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
