class JsonParser {
  JsonParser._();

  static List<dynamic> extractList(dynamic data, {List<String> keys = const []}) {
    if (data is List) return data;
    if (data is! Map) return [];

    final allKeys = [...keys, 'results', 'data', 'conversations', 'messages'];
    for (final key in allKeys) {
      final value = data[key];
      if (value is List) return value;
    }
    return [];
  }

  static Map<String, dynamic>? asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  static int? parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
}
