import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vendor_model.dart';
import '../models/module_model.dart';
import '../models/product_model.dart';
import 'api_provider.dart';

/// Search result model
class SearchResult {
  final List<VendorModel> stores;
  final List<ModuleModel> services;
  final List<ProductModel> products;

  SearchResult({
    required this.stores,
    required this.services,
    required this.products,
  });

  int get totalCount => stores.length + services.length + products.length;
}

/// Search provider that searches across stores, services, and products
final searchProvider = FutureProvider.family<SearchResult, String>((ref, query) async {
  if (query.trim().isEmpty) {
    return SearchResult(stores: [], services: [], products: []);
  }

  final searchQuery = query.toLowerCase().trim();

  // Get all modules (services)
  final modulesAsync = ref.watch(modulesProvider);
  final allModules = await modulesAsync.when(
    data: (modules) => Future.value(modules),
    loading: () => Future.value(<ModuleModel>[]),
    error: (_, __) => Future.value(<ModuleModel>[]),
  );

  // Get all stores from all modules
  final allStores = <VendorModel>[];
  for (final module in allModules) {
    try {
      final stores = await ref.read(storesByModuleProvider(module.id).future);
      allStores.addAll(stores);
    } catch (_) {
      // Skip modules that fail
      continue;
    }
  }

  // Get products from popular items and campaign items for faster search
  final allProducts = <ProductModel>[];
  try {
    // Get popular items across all modules
    final popularProducts = await ref.read(
      popularItemsProvider(
        const PopularItemsArgs(type: 'all', moduleId: null),
      ).future,
    );
    allProducts.addAll(popularProducts);
  } catch (_) {
    // Continue if popular items fail
  }

  // Also search products from stores that match the query (more targeted)
  final matchingStores = allStores.where((store) {
    return store.name.toLowerCase().contains(searchQuery) ||
        store.shortDescription.toLowerCase().contains(searchQuery);
  }).take(10).toList(); // Limit to 10 matching stores

  for (final store in matchingStores) {
    try {
      final products = await ref.read(
        storeItemsByCategoryProvider(
          StoreItemsArgs(
            storeId: store.id,
            categoryId: 0,
            offset: 1,
            limit: 30, // Reduced limit for performance
          ),
        ).future,
      );
      allProducts.addAll(products);
    } catch (_) {
      // Skip stores that fail
      continue;
    }
  }

  // Filter stores
  final filteredStores = allStores.where((store) {
    return store.name.toLowerCase().contains(searchQuery) ||
        store.shortDescription.toLowerCase().contains(searchQuery) ||
        store.location.toLowerCase().contains(searchQuery) ||
        store.categories.any((cat) => cat.toLowerCase().contains(searchQuery));
  }).toList();

  // Filter services (modules)
  final filteredServices = allModules.where((module) {
    return module.name.toLowerCase().contains(searchQuery) ||
        module.description.toLowerCase().contains(searchQuery) ||
        module.moduleType.toLowerCase().contains(searchQuery);
  }).toList();

  // Filter products
  final filteredProducts = allProducts.where((product) {
    return product.name.toLowerCase().contains(searchQuery) ||
        product.description.toLowerCase().contains(searchQuery) ||
        product.category.toLowerCase().contains(searchQuery);
  }).toList();

  return SearchResult(
    stores: filteredStores,
    services: filteredServices,
    products: filteredProducts,
  );
});

