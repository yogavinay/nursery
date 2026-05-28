import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/plants/data/plant_repository.dart';
import '../../features/plants/domain/plant_model.dart';
import '../../features/plants/domain/category_model.dart';

final plantRepositoryProvider = Provider<PlantRepository>((ref) {
  return PlantRepository();
});

final allPlantsProvider = StreamProvider<List<PlantModel>>((ref) {
  return ref.read(plantRepositoryProvider).watchPlants();
});

final allPlantsAdminProvider = StreamProvider<List<PlantModel>>((ref) {
  return ref.read(plantRepositoryProvider).watchPlants(activeOnly: false);
});

final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.read(plantRepositoryProvider).watchCategories();
});

final allCategoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.read(plantRepositoryProvider).watchCategories(activeOnly: false);
});

final featuredPlantsProvider = FutureProvider<List<PlantModel>>((ref) {
  return ref.read(plantRepositoryProvider).getFeaturedPlants();
});

final newArrivalsProvider = FutureProvider<List<PlantModel>>((ref) {
  return ref.read(plantRepositoryProvider).getNewArrivals();
});

final specialOffersProvider = FutureProvider<List<PlantModel>>((ref) {
  return ref.read(plantRepositoryProvider).getSpecialOffers();
});

final plantsByCategoryProvider =
    FutureProvider.family<List<PlantModel>, String>((ref, categoryId) {
  return ref.read(plantRepositoryProvider).getPlantsByCategory(categoryId);
});

final plantByIdProvider =
    FutureProvider.family<PlantModel?, String>((ref, plantId) {
  return ref.read(plantRepositoryProvider).getPlantById(plantId);
});

final plantSearchProvider =
    FutureProvider.family<List<PlantModel>, String>((ref, query) {
  return ref.read(plantRepositoryProvider).searchPlants(query);
});
