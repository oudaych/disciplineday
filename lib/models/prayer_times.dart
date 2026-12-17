
class PrayerTimes {
  final Map<String, String> timings;
  final String date;

  const PrayerTimes({
    required this.timings,
    required this.date,
  });

  factory PrayerTimes.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final rawTimings = data['timings'] as Map<String, dynamic>;
    final dateData = data['date'] as Map<String, dynamic>;

    const prayerNames = [
      'Fajr',
      'Dhuhr',
      'Asr',
      'Maghrib',
      'Isha',
    ];

    final timings = <String, String>{};

    for (final prayer in prayerNames) {
      final rawTime = rawTimings[prayer] as String;
      timings[prayer] = rawTime.split(' ').first;
    }

    return PrayerTimes(
      timings: timings,
      date: dateData['readable'] as String,
    );
  }
}
