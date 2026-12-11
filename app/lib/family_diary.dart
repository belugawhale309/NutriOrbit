import 'package:characters/characters.dart';

import 'food_diary.dart';
import 'hydration_log.dart';

enum ProfileRole { adult, child }

class FamilyProfile {
  const FamilyProfile._(this.id, this.name, this.role);

  final int id;
  final String name;
  final ProfileRole role;
}

class FamilyDiary {
  static const self = FamilyProfile._(0, 'My diary', ProfileRole.adult);

  final Map<int, FamilyProfile> _profiles = {self.id: self};
  final Map<int, HydrationLog> _adultHydration = {self.id: HydrationLog()};
  final Map<int, FoodDiary> _foodDiaries = {self.id: FoodDiary()};
  final Map<int, Set<DateTime>> _childWaterDays = {};
  int _lastId = self.id;

  Iterable<FamilyProfile> get profiles => _profiles.values;

  static String? validateName(String input) {
    final name = input.trim();
    if (name.isEmpty) return 'Enter a nickname.';
    if (name.characters.length > 40) {
      return 'Use a nickname of 40 characters or fewer.';
    }
    return null;
  }

  FamilyProfile add({
    required String name,
    required ProfileRole role,
    required bool hasConsent,
  }) {
    final nameError = validateName(name);
    if (nameError != null) throw ArgumentError(nameError);
    if (!hasConsent) throw StateError('Consent is required.');

    final profile = FamilyProfile._(++_lastId, name.trim(), role);
    _profiles[profile.id] = profile;
    switch (role) {
      case ProfileRole.adult:
        _adultHydration[profile.id] = HydrationLog();
        _foodDiaries[profile.id] = FoodDiary();
      case ProfileRole.child:
        _childWaterDays[profile.id] = {};
    }
    return profile;
  }

  FoodDiary foodDiary(int profileId) =>
      _foodDiaries[profileId] ??
      (throw StateError('An adult profile is required.'));

  int waterTotal(int profileId, DateTime date) =>
      _adultLog(profileId).totalFor(date);

  void adjustWater(int profileId, DateTime date, int millilitres) =>
      _adultLog(profileId).adjust(date, millilitres);

  bool waterHabit(int profileId, DateTime date) =>
      _childDays(profileId).contains(localCalendarDay(date));

  void setWaterHabit(int profileId, DateTime date, bool didDrinkWater) {
    final days = _childDays(profileId);
    final day = localCalendarDay(date);
    if (didDrinkWater) {
      days.add(day);
    } else {
      days.remove(day);
    }
  }

  void remove(int profileId) {
    if (profileId == self.id) {
      throw StateError('The default diary is required.');
    }
    _profiles.remove(profileId);
    _adultHydration.remove(profileId);
    _foodDiaries.remove(profileId);
    _childWaterDays.remove(profileId);
  }

  HydrationLog _adultLog(int id) =>
      _adultHydration[id] ??
      (throw StateError('An adult profile is required.'));

  Set<DateTime> _childDays(int id) =>
      _childWaterDays[id] ?? (throw StateError('A child profile is required.'));
}
