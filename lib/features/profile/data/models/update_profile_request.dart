// ignore_for_file: prefer_initializing_formals

const Object _unset = Object();

/// Partial update payload for `PATCH /patients/me`.
///
/// Only fields explicitly passed to the constructor are serialized into [toJson].
/// Passing `displayName: null` explicitly sends `{"displayName": null}` to clear it,
/// whereas omitting `displayName` leaves it out of the JSON map.
class UpdateProfileRequest {
  const UpdateProfileRequest({
    Object? fullName = _unset,
    Object? displayName = _unset,
    Object? language = _unset,
    Object? timezone = _unset,
  }) : _fullName = fullName,
       _displayName = displayName,
       _language = language,
       _timezone = timezone;

  final Object? _fullName;
  final Object? _displayName;
  final Object? _language;
  final Object? _timezone;

  bool get hasFullName => !identical(_fullName, _unset);
  bool get hasDisplayName => !identical(_displayName, _unset);
  bool get hasLanguage => !identical(_language, _unset);
  bool get hasTimezone => !identical(_timezone, _unset);

  String? get fullName => hasFullName ? _fullName as String? : null;
  String? get displayName => hasDisplayName ? _displayName as String? : null;
  String? get language => hasLanguage ? _language as String? : null;
  String? get timezone => hasTimezone ? _timezone as String? : null;

  bool get isEmpty =>
      !hasFullName && !hasDisplayName && !hasLanguage && !hasTimezone;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (hasFullName) data['fullName'] = _fullName;
    if (hasDisplayName) data['displayName'] = _displayName;
    if (hasLanguage) data['language'] = _language;
    if (hasTimezone) data['timezone'] = _timezone;
    return data;
  }
}
