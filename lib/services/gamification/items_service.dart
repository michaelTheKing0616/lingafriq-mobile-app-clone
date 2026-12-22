import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';

class ItemsService {
  final Dio _dio;

  ItemsService(this._dio);

  /// Get all magic items from the stored server catalog.
  Future<List<dynamic>> getAllItems() async {
    try {
      final response =
          await _dio.get(ApiContract.url(ApiContract.items.list));
      final List<dynamic>? items = storedItemsListFromResponse(response.data);
      if (items == null) {
        throw StateError('Items catalog response has no stored list');
      }
      return items;
    } catch (e) {
      rethrow;
    }
  }

  /// Get user inventory
  Future<List<dynamic>> getUserInventory(String userId) async {
    try {
      final response = await _dio
          .get(ApiContract.url(ApiContract.items.userInventory(userId)));
      final List<dynamic>? items = storedItemsListFromResponse(response.data);
      if (items == null) {
        throw StateError('Inventory response has no stored list');
      }
      return items;
    } catch (e) {
      rethrow;
    }
  }

  /// Claim item. Success requires a stored server receipt.
  Future<Map<String, dynamic>> claimItem(
    String userId,
    String itemCode, {
    int qty = 1,
  }) async {
    try {
      final response = await _dio.post(
        ApiContract.url(ApiContract.items.userClaim(userId)),
        data: {'item_code': itemCode, 'qty': qty},
      );
      final Map<String, dynamic>? receipt = storedItemClaimReceipt(
        statusCode: response.statusCode,
        data: response.data,
        itemCode: itemCode,
      );
      if (receipt == null) {
        throw StateError('Claim response has no stored receipt');
      }
      return receipt;
    } catch (e) {
      rethrow;
    }
  }

  /// Use item
  Future<Map<String, dynamic>> useItem(String userId, String itemId) async {
    try {
      final response = await _dio.post(
        ApiContract.url(ApiContract.items.userUse(userId)),
        data: {'item_id': itemId},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}

/// Reads a stored catalog or inventory list. Missing lists stay missing.
List<dynamic>? storedItemsListFromResponse(dynamic data) {
  if (data is List) return data;
  final Map<String, dynamic>? payload = _asStringKeyedMap(data);
  if (payload == null) return null;
  for (final String key in <String>['items', 'data', 'inventory', 'results']) {
    final dynamic value = payload[key];
    if (value is List) return value;
    final Map<String, dynamic>? nested = _asStringKeyedMap(value);
    if (nested == null) continue;
    for (final String nestedKey in <String>['items', 'inventory', 'results']) {
      final dynamic nestedValue = nested[nestedKey];
      if (nestedValue is List) return nestedValue;
    }
  }
  return null;
}

/// A purchase receipt is stored only when the server recorded success or the
/// claimed item. An empty 200 is not a receipt.
Map<String, dynamic>? storedItemClaimReceipt({
  required int? statusCode,
  required dynamic data,
  required String itemCode,
}) {
  if (statusCode != 200 && statusCode != 201) return null;
  final Map<String, dynamic>? payload = _asStringKeyedMap(data);
  if (payload == null) return null;
  if (payload['success'] == false || payload['ok'] == false) return null;

  final bool flaggedSuccess =
      payload['success'] == true || payload['ok'] == true;
  if (flaggedSuccess) return payload;

  final String? storedCode = _storedText(
    payload['item_code'] ?? payload['code'] ?? payload['itemCode'],
  );
  if (storedCode != null && storedCode == itemCode) return payload;

  for (final String key in <String>['item', 'claimed', 'receipt', 'data']) {
    final Map<String, dynamic>? nested = _asStringKeyedMap(payload[key]);
    if (nested == null) continue;
    if (nested['success'] == false || nested['ok'] == false) return null;
    if (nested['success'] == true || nested['ok'] == true) return payload;
    final String? nestedCode = _storedText(
      nested['item_code'] ?? nested['code'] ?? nested['itemCode'] ?? nested['id'],
    );
    if (nestedCode != null && nestedCode == itemCode) return payload;
  }
  return null;
}

Map<String, dynamic>? _asStringKeyedMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return null;
}

String? _storedText(dynamic value) {
  if (value == null) return null;
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}
