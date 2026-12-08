class CuacaIklimLahan {
  const CuacaIklimLahan({
    required this.cuaca,
    required this.iklim,
  });

  final CuacaTerkini cuaca;
  final IklimHistoris iklim;

  factory CuacaIklimLahan.fromJson(Map<String, dynamic> json) {
    return CuacaIklimLahan(
      cuaca: CuacaTerkini.fromJson(_object(json['data_lingkungan'])),
      iklim: IklimHistoris.fromJson(_object(json['iklim_historis'])),
    );
  }
}

class CuacaTerkini {
  const CuacaTerkini({
    required this.status,
    required this.source,
    required this.message,
    required this.description,
    required this.timezone,
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.precipitation,
    required this.windSpeed,
    required this.temperatureUnit,
    required this.humidityUnit,
    required this.precipitationUnit,
    required this.windSpeedUnit,
  });

  final String status;
  final String source;
  final String message;
  final String? description;
  final String? timezone;
  final String? time;
  final double? temperature;
  final double? humidity;
  final double? precipitation;
  final double? windSpeed;
  final String? temperatureUnit;
  final String? humidityUnit;
  final String? precipitationUnit;
  final String? windSpeedUnit;

  factory CuacaTerkini.fromJson(Map<String, dynamic> json) {
    final current = _optionalObject(json['current']);
    final units = _optionalObject(json['units']);
    return CuacaTerkini(
      status: _text(json['status']) ?? 'unavailable',
      source: _text(json['source']) ?? 'Open-Meteo',
      message: _text(json['message']) ?? 'Data cuaca belum tersedia.',
      description: _text(json['weather_description']),
      timezone: _text(json['timezone']),
      time: _text(current['time']),
      temperature: _number(current['temperature_2m']),
      humidity: _number(current['relative_humidity_2m']),
      precipitation: _number(current['precipitation']),
      windSpeed: _number(current['wind_speed_10m']),
      temperatureUnit: _text(units['temperature_2m']),
      humidityUnit: _text(units['relative_humidity_2m']),
      precipitationUnit: _text(units['precipitation']),
      windSpeedUnit: _text(units['wind_speed_10m']),
    );
  }
}

class IklimHistoris {
  const IklimHistoris({
    required this.status,
    required this.source,
    required this.message,
    required this.rainfall30d,
    required this.rainfallAnnual,
    required this.rainfall30dUnit,
    required this.rainfallAnnualUnit,
    required this.latestDataDate,
  });

  final String status;
  final String source;
  final String message;
  final double? rainfall30d;
  final double? rainfallAnnual;
  final String? rainfall30dUnit;
  final String? rainfallAnnualUnit;
  final String? latestDataDate;

  factory IklimHistoris.fromJson(Map<String, dynamic> json) {
    final units = _optionalObject(json['units']);
    return IklimHistoris(
      status: _text(json['status']) ?? 'unavailable',
      source: _text(json['source']) ?? 'NASA POWER',
      message: _text(json['message']) ?? 'Data iklim belum tersedia.',
      rainfall30d: _number(json['rainfall_30d']),
      rainfallAnnual: _number(json['rainfall_annual']),
      rainfall30dUnit: _text(units['rainfall_30d']),
      rainfallAnnualUnit: _text(units['rainfall_annual']),
      latestDataDate: _text(json['latest_data_date']),
    );
  }
}

Map<String, dynamic> _object(Object? value) {
  if (value is! Map) throw const FormatException('Data lingkungan tidak valid.');
  return Map<String, dynamic>.from(value);
}

Map<String, dynamic> _optionalObject(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String? _text(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double? _number(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim().replaceAll(',', '.'));
  return null;
}
