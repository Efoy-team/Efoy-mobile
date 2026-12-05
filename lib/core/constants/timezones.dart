/// Curated IANA timezone entry with a human-friendly label.
class TimezoneOption {
  const TimezoneOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// Curated list of supported IANA timezones (no external timezone package).
abstract final class AppTimezones {
  static const String defaultTimezone = 'Africa/Addis_Ababa';

  static const List<TimezoneOption> supported = [
    TimezoneOption(
      id: 'Africa/Addis_Ababa',
      label: 'Addis Ababa (Africa/Addis_Ababa)',
    ),
    TimezoneOption(id: 'Africa/Nairobi', label: 'Nairobi (Africa/Nairobi)'),
    TimezoneOption(id: 'Africa/Cairo', label: 'Cairo (Africa/Cairo)'),
    TimezoneOption(id: 'Africa/Lagos', label: 'Lagos (Africa/Lagos)'),
    TimezoneOption(
      id: 'Africa/Johannesburg',
      label: 'Johannesburg (Africa/Johannesburg)',
    ),
    TimezoneOption(id: 'UTC', label: 'UTC'),
    TimezoneOption(id: 'Europe/London', label: 'London (Europe/London)'),
    TimezoneOption(id: 'Europe/Paris', label: 'Paris (Europe/Paris)'),
    TimezoneOption(id: 'Europe/Berlin', label: 'Berlin (Europe/Berlin)'),
    TimezoneOption(id: 'Asia/Dubai', label: 'Dubai (Asia/Dubai)'),
    TimezoneOption(id: 'Asia/Riyadh', label: 'Riyadh (Asia/Riyadh)'),
    TimezoneOption(id: 'Asia/Kolkata', label: 'Kolkata (Asia/Kolkata)'),
    TimezoneOption(id: 'Asia/Shanghai', label: 'Shanghai (Asia/Shanghai)'),
    TimezoneOption(id: 'Asia/Tokyo', label: 'Tokyo (Asia/Tokyo)'),
    TimezoneOption(
      id: 'America/New_York',
      label: 'New York (America/New_York)',
    ),
    TimezoneOption(id: 'America/Chicago', label: 'Chicago (America/Chicago)'),
    TimezoneOption(id: 'America/Denver', label: 'Denver (America/Denver)'),
    TimezoneOption(
      id: 'America/Los_Angeles',
      label: 'Los Angeles (America/Los_Angeles)',
    ),
    TimezoneOption(id: 'America/Toronto', label: 'Toronto (America/Toronto)'),
    TimezoneOption(id: 'Australia/Sydney', label: 'Sydney (Australia/Sydney)'),
  ];

  static final Set<String> _supportedIds = {
    for (final option in supported) option.id,
  };

  static bool isSupported(String timezone) => _supportedIds.contains(timezone);

  /// Ensures any timezone returned by the backend remains selectable.
  static List<TimezoneOption> optionsWithCurrent(String? current) {
    if (current == null || current.isEmpty || isSupported(current)) {
      return supported;
    }
    return [TimezoneOption(id: current, label: current), ...supported];
  }
}
