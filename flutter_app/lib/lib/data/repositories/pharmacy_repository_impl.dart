// ADDED (pharmacy screen build-out): online-first implementation, same
// _unwrap()/query-param-building pattern as PrescriptionRepositoryImpl,
// minus the offline outbox (see pharmacy_repository.dart doc comment).
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/stock_item_model.dart';
import 'package:mustteach_emr/data/repositories/pharmacy_repository.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  final ApiClient _apiClient;

  PharmacyRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }

  @override
  Future<StockItemSearchResult> searchStockItems({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'item_name',
    String orderDir = 'asc',
    String? locationId,
    String? itemType,
    bool? lowStock,
    bool? expired,
  }) async {
    final response = await _apiClient.get(Endpoints.pharmacyStockItems, queryParameters: {
      if (search != null && search.trim().length >= 2) 'search': search.trim(),
      'page': page,
      'limit': limit,
      'orderBy': orderBy,
      'orderDir': orderDir,
      if (locationId != null && locationId.isNotEmpty) 'locationId': locationId,
      if (itemType != null && itemType.isNotEmpty) 'itemType': itemType,
      if (lowStock == true) 'lowStock': true,
      if (expired == true) 'expired': true,
    });
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return StockItemSearchResult.fromJson(raw);
  }

  @override
  Future<StockItemModel> getStockItem(String itemId) async {
    final response = await _apiClient.get('${Endpoints.pharmacyStockItems}/$itemId');
    return StockItemModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<StockItemModel> createStockItem({
    String? locationId,
    String? drugId,
    required String itemName,
    String itemType = 'drug',
    String? batchNo,
    String? expiryDate,
    num quantityInStock = 0,
    num? reorderLevel,
    String? unit,
    num? unitCost,
    String? supplier,
    String? receivedDate,
  }) async {
    final response = await _apiClient.post(Endpoints.pharmacyStockItems, data: {
      if (locationId != null && locationId.isNotEmpty) 'locationId': locationId,
      if (drugId != null && drugId.isNotEmpty) 'drugId': drugId,
      'itemName': itemName,
      'itemType': itemType,
      if (batchNo != null && batchNo.isNotEmpty) 'batchNo': batchNo,
      if (expiryDate != null && expiryDate.isNotEmpty) 'expiryDate': expiryDate,
      'quantityInStock': quantityInStock,
      if (reorderLevel != null) 'reorderLevel': reorderLevel,
      if (unit != null && unit.isNotEmpty) 'unit': unit,
      if (unitCost != null) 'unitCost': unitCost,
      if (supplier != null && supplier.isNotEmpty) 'supplier': supplier,
      if (receivedDate != null && receivedDate.isNotEmpty) 'receivedDate': receivedDate,
    });
    return StockItemModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<StockItemModel> updateStockItem(
    String itemId, {
    String? locationId,
    String? drugId,
    String? itemName,
    String? itemType,
    String? batchNo,
    String? expiryDate,
    num? quantityInStock,
    num? reorderLevel,
    String? unit,
    num? unitCost,
    String? supplier,
    String? receivedDate,
  }) async {
    final response = await _apiClient.put('${Endpoints.pharmacyStockItems}/$itemId', data: {
      if (locationId != null) 'locationId': locationId,
      if (drugId != null) 'drugId': drugId,
      if (itemName != null && itemName.isNotEmpty) 'itemName': itemName,
      if (itemType != null && itemType.isNotEmpty) 'itemType': itemType,
      if (batchNo != null) 'batchNo': batchNo,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (quantityInStock != null) 'quantityInStock': quantityInStock,
      if (reorderLevel != null) 'reorderLevel': reorderLevel,
      if (unit != null) 'unit': unit,
      if (unitCost != null) 'unitCost': unitCost,
      if (supplier != null) 'supplier': supplier,
      if (receivedDate != null) 'receivedDate': receivedDate,
    });
    return StockItemModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<void> deleteStockItem(String itemId) async {
    await _apiClient.delete('${Endpoints.pharmacyStockItems}/$itemId');
  }

  @override
  Future<List<StockLocationModel>> listStockLocations() async {
    final response = await _apiClient.get(Endpoints.pharmacyStockLocations);
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    final list = (raw['data'] as List<dynamic>?) ?? [];
    return list.map((e) => StockLocationModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
