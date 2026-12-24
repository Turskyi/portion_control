import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/enums/language.dart';
import 'package:portion_control/domain/models/user_details.dart';

abstract interface class IUserPreferencesRepository {
  const IUserPreferencesRepository();

  /// The method is designed to return a `double?`, meaning it can either
  /// return a valid double value or null if no value exists.
  double? getHeight();

  int? getAge();

  String? getGender();

  String? getHeightRecordPhotoPath();

  Future<bool> saveHeightRecordPhotoPath(String path);

  Future<bool> deleteHeightRecordPhotoPath();

  UserDetails getUserDetails();

  /// Get Date of Birth.
  DateTime? getDateOfBirth();

  Future<bool> saveDateOfBirth(DateTime dateOfBirth);

  /// Returns whether the value was successfully saved to persistent storage.
  Future<bool> saveHeight(double height);

  Future<bool> saveAge(int height);

  Future<bool> saveGender(Gender gender);

  Future<bool> saveUserDetails(UserDetails userDetails);

  Future<bool> saveMealsConfirmed();

  bool get isMealsConfirmedForToday;

  double getLastPortionControl();

  Future<bool> savePortionControl(double limit);

  /// Reminder settings for logging weight.
  bool isWeightReminderEnabled();

  Future<bool> saveWeightReminderEnabled(bool enabled);

  /// Returns stored reminder time in "HH:mm" format, or null if not set.
  String? getWeightReminderTimeString();

  Future<bool> saveWeightReminderTimeString(String timeString);

  Future<double> getMaxConsumptionWhenWeightDecreased();

  Future<double> getMinConsumptionWhenWeightIncreased();

  Language getLanguage();

  String getLanguageIsoCode();

  bool isLocalStorageNoticeDismissed();

  Future<bool> saveLocalStorageNoticeDismissed();
}
