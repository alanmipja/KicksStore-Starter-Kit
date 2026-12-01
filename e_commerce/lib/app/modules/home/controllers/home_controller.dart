import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class HomeController extends GetxController {
  HomeController(this._productRepository);

  final ProductRepository _productRepository;

  final selectedCategory = 'Semua'.obs;
  final searchQuery = ''.obs;
  final sortBy = 'default'.obs;
  final searchController = TextEditingController();
  final favoriteIds = <String>{}.obs;
  final categories = const ['Semua', 'Running', 'Basketball', 'Lifestyle'];
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final products = <ProductModel>[
    const ProductModel(
      id: 'shoe-01',
      name: 'Nike Air Jordan 1 High OG',
      category: 'Basketball',
      price: 2499000,
      rating: 4.9,
      reviewCount: 312,
      imageUrl:
          'https://images.unsplash.com/photo-1552346154-21d32810aba3?auto=format&fit=crop&w=800&q=80',
      description:
          'Sepatu legendaris dengan material kulit premium, bantalan Air-Sole klasik, dan sol traksi karet tangguh untuk gaya hidup dan performa maksimal.',
    ),
    const ProductModel(
      id: 'shoe-02',
      name: 'Nike Air Max 270',
      category: 'Lifestyle',
      price: 1899000,
      rating: 4.8,
      reviewCount: 186,
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
      description:
          'Sneakers ringan dengan bantalan responsif dan desain modern untuk kenyamanan sehari-hari.',
    ),
    const ProductModel(
      id: 'shoe-03',
      name: 'Adidas Ultraboost',
      category: 'Running',
      price: 2199000,
      rating: 4.7,
      reviewCount: 154,
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
      description:
          'Sepatu lari dengan bantalan empuk dan upper fleksibel untuk menemani setiap langkah.',
    ),
    const ProductModel(
      id: 'shoe-04',
      name: 'New Balance 574',
      category: 'Lifestyle',
      price: 1599000,
      rating: 4.8,
      reviewCount: 98,
      imageUrl:
          'https://images.unsplash.com/photo-1495555961986-6d4c1ecb7be3?auto=format&fit=crop&w=800&q=80',
      description:
          'Sneakers klasik dengan material pilihan dan kenyamanan untuk aktivitas kasual.',
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    debounce(searchQuery, (_) {}, time: const Duration(milliseconds: 300));
    favoriteIds.assignAll(
      _productRepository.getWishlist().map((product) => product.id),
    );
    fetchProducts();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchProducts() async {
    final hadVisibleProducts = products.isNotEmpty;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _productRepository.fetchProducts();

      switch (result) {
        case Success(data: final remoteProducts):
          products.assignAll(remoteProducts);
          Get.snackbar(
            'Katalog Berhasil Diperbarui',
            'Berhasil mengunduh ${remoteProducts.length} sepatu terbaru dari server!',
            backgroundColor: AppColors.success,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
          );
        case Failure(error: final error):
          errorMessage.value = error;
          if (hadVisibleProducts) {
            Get.snackbar(
              'Mode Offline',
              'Koneksi ke server terputus. Produk yang sudah tampil tetap tersedia.',
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              icon: const Icon(Icons.wifi_off_rounded, color: Colors.white),
            );
          }
      }
    } finally {
      isLoading.value = false;
    }
  }

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  List<ProductModel> get filteredProducts {
    var filtered = products.toList();

    if (selectedCategory.value != 'Semua') {
      filtered = filtered
          .where(
            (product) =>
                product.category.toLowerCase() ==
                selectedCategory.value.toLowerCase(),
          )
          .toList();
    }

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered
          .where(
            (product) =>
                product.name.toLowerCase().contains(query) ||
                product.description.toLowerCase().contains(query),
          )
          .toList();
    }

    switch (sortBy.value) {
      case 'price_low':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'default':
      default:
        break;
    }
    return filtered;
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void setSortBy(String sortOption) => sortBy.value = sortOption;

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);

  Future<void> toggleFavorite(String productId) async {
    final product = products.firstWhereOrNull((item) => item.id == productId);
    if (product == null) return;

    final isNowFavorite = await _productRepository.toggleWishlist(product);
    if (isNowFavorite) {
      favoriteIds.add(productId);
      Get.snackbar(
        'Disimpan ke Wishlist',
        'Sepatu berhasil ditambahkan ke daftar favorit!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4F46E5).withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.favorite, color: Colors.white),
      );
    } else {
      favoriteIds.remove(productId);
    }
  }

  void changeCategory(String category) {
    if (categories.contains(category)) {
      selectedCategory.value = category;
    }
  }

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }

  void addToCart(ProductModel product, {int quantity = 1, String size = '42'}) {
    cartController.addItem(product, quantity: quantity, size: size);
    Get.snackbar(
      'Keranjang',
      '${product.name} ditambahkan ke keranjang.',
      duration: const Duration(seconds: 1),
    );
  }
}
