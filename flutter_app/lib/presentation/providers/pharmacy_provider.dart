// ADDED (pharmacy screen build-out): mirrors PrescriptionNotifier's shape
// (search state + last-query tracking for refresh), minus the offline
// pendingSyncCount/syncNow machinery — see pharmacy_repository.dart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/stock_item_model.dart';
import 'package:mustteach_emr/data/repositories/pharmacy_repository.dart';
import 'package:mustteach_emr/data/repositories/pharmacy_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

class PharmacyState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final StockItemSearchResult? searchResult;
  final List<StockLocationModel> locations;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastLocationId;
  final String? lastItemType;
  final bool lastLowStock;
  final bool lastExpired;

  PharmacyState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.locations = const [],
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'item_name',
    this.lastOrderDir = 'asc',
    this.lastLocationId,
    this.lastItemType,
    this.lastLowStock = false,
    this.lastExpired = false,
  });

  PharmacyState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    StockItemSearchResult? searchResult,
    List<StockLocationModel>? locations,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastLocationId,
    String? lastItemType,
    bool? lastLowStock,
    bool? lastExpired,
    bool clearLastQuery = false,
    bool clearLastLocationId = false,
    bool clearLastItemType = false,
  }) {
    return PharmacyState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      locations: locations ?? this.locations,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastLocationId: clearLastLocationId ? null : lastLocationId ?? this.lastLocationId,
      lastItemType: clearLastItemType ? null : lastItemType ?? this.lastItemType,
      lastLowStock: lastLowStock ?? this.lastLowStock,
      lastExpired: lastExpired ?? this.lastExpired,
    );
  }
}

class PharmacyNotifier extends StateNotifier<PharmacyState> {
  final PharmacyRepository _repository;

  PharmacyNotifier(this._repository) : super(PharmacyState());

  Future<void> searchStockItems({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'item_name',
    String orderDir = 'asc',
    String? locationId,
    String? itemType,
    bool lowStock = false,
    bool expired = false,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastLocationId: locationId,
        lastItemType: itemType,
        lastLowStock: lowStock,
        lastExpired: expired,
        clearLastQuery: query == null,
        clearLastLocationId: locationId == null,
        clearLastItemType: itemType == null,
      );
      final result = await _repository.searchStockItems(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        locationId: locationId,
        itemType: itemType,
        lowStock: lowStock,
        expired: expired,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchStockItems(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      locationId: state.lastLocationId,
      itemType: state.lastItemType,
      lowStock: state.lastLowStock,
      expired: state.lastExpired,
    );
  }

  Future<void> loadLocations() async {
    try {
      final locations = await _repository.listStockLocations();
      state = state.copyWith(locations: locations);
    } catch (_) {
      // Non-fatal — the location filter/picker just shows empty. The main
      // list search surfaces its own errors independently.
    }
  }

  /// Returns the created item on success, or null on failure — check
  /// state.error.
  Future<StockItemModel?> createStockItem({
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
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final created = await _repository.createStockItem(
        locationId: locationId,
        drugId: drugId,
        itemName: itemName,
        itemType: itemType,
        batchNo: batchNo,
        expiryDate: expiryDate,
        quantityInStock: quantityInStock,
        reorderLevel: reorderLevel,
        unit: unit,
        unitCost: unitCost,
        supplier: supplier,
        receivedDate: receivedDate,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return created;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  /// Returns the updated item on success, or null on failure — check
  /// state.error.
  Future<StockItemModel?> updateStockItem(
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
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final updated = await _repository.updateStockItem(
        itemId,
        locationId: locationId,
        drugId: drugId,
        itemName: itemName,
        itemType: itemType,
        batchNo: batchNo,
        expiryDate: expiryDate,
        quantityInStock: quantityInStock,
        reorderLevel: reorderLevel,
        unit: unit,
        unitCost: unitCost,
        supplier: supplier,
        receivedDate: receivedDate,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return updated;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  Future<bool> deleteStockItem(String itemId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.deleteStockItem(itemId);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final pharmacyRepositoryProvider = Provider<PharmacyRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PharmacyRepositoryImpl(apiClient: apiClient);
});

final pharmacyProvider = StateNotifierProvider<PharmacyNotifier, PharmacyState>((ref) {
  final repo = ref.watch(pharmacyRepositoryProvider);
  return PharmacyNotifier(repo);
});
