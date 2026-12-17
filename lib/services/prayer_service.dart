
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/prayer_times.dart';

class PrayerService {
  static const String _baseUrl = 'https://api.aladhan.com/v1';

  static const String city = 'La Soukra';
  static const String country = 'Tunisia';
  static const int calculationMethod = 18;

  Future<PrayerTimes> getPrayerTimes({DateTime? date}) async {
    final selectedDate = date ?? DateTime.now();
    final formattedDate = DateFormat('dd-MM-yyyy').format(selectedDate);

    final uri = Uri.parse(
      '$_baseUrl/timingsByCity/$formattedDate',
    ).replace(
      queryParameters: {
        'city': city,
        'country': country,
        'method': calculationMethod.toString(),
      },
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 20),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to retrieve prayer times. '
        'Server error: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    if (decoded['code'] != 200) {
      throw Exception('The prayer-time service returned an error.');
    }

    return PrayerTimes.fromJson(decoded);
  }
}
