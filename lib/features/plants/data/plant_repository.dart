import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/plant_model.dart';
import '../domain/category_model.dart';

class PlantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _plantsRef => _firestore.collection('plants');
  CollectionReference get _categoriesRef => _firestore.collection('categories');

  // ─── Plants ───────────────────────────────────────────

  Stream<List<PlantModel>> watchPlants({bool activeOnly = true}) {
    Query query = _plantsRef;
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<List<PlantModel>> getPlants({bool activeOnly = true}) async {
    Query query = _plantsRef;
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<PlantModel>> getPlantsByCategory(String categoryId) async {
    final snapshot = await _plantsRef
        .where('categoryId', isEqualTo: categoryId)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<PlantModel>> getFeaturedPlants() async {
    final snapshot = await _plantsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: 'popular')
        .get();
    return snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<PlantModel>> getNewArrivals({int limit = 10}) async {
    final snapshot = await _plantsRef
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<PlantModel>> getSpecialOffers() async {
    final snapshot = await _plantsRef
        .where('isActive', isEqualTo: true)
        .where('discountPrice', isGreaterThan: 0)
        .get();
    return snapshot.docs
        .map((doc) =>
            PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<PlantModel?> getPlantById(String id) async {
    final doc = await _plantsRef.doc(id).get();
    if (!doc.exists) return null;
    return PlantModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<PlantModel>> searchPlants(String query) async {
    final allPlants = await getPlants();
    final lowerQuery = query.toLowerCase();

    // Split query into individual words for multi-word matching
    final queryWords = lowerQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    // Filter plants that match any query word
    final matches = allPlants.where((plant) {
      final name = plant.name.toLowerCase();
      final sciName = plant.scientificName.toLowerCase();
      final desc = plant.description.toLowerCase();
      final tags = plant.tags.map((t) => t.toLowerCase()).toList();

      // Check if all query words match somewhere in the plant data
      return queryWords.every((word) =>
          name.contains(word) ||
          sciName.contains(word) ||
          desc.contains(word) ||
          tags.any((tag) => tag.contains(word)));
    }).toList();

    // Sort results: names starting with query first, then alphabetical
    matches.sort((a, b) {
      final aStartsWith = a.name.toLowerCase().startsWith(lowerQuery);
      final bStartsWith = b.name.toLowerCase().startsWith(lowerQuery);
      if (aStartsWith && !bStartsWith) return -1;
      if (!aStartsWith && bStartsWith) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return matches;
  }

  Future<String> addPlant(PlantModel plant) async {
    final doc = await _plantsRef.add(plant.toMap());
    return doc.id;
  }

  Future<void> updatePlant(PlantModel plant) async {
    await _plantsRef.doc(plant.id).update(plant.toMap());
  }

  Future<void> deletePlant(String id) async {
    await _plantsRef.doc(id).delete();
  }

  Future<void> togglePlantActive(String id, bool isActive) async {
    await _plantsRef.doc(id).update({'isActive': isActive});
  }

  // ─── Categories ───────────────────────────────────────

  Stream<List<CategoryModel>> watchCategories({bool activeOnly = true}) {
    Query query = _categoriesRef;
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
            CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<List<CategoryModel>> getCategories({bool activeOnly = true}) async {
    Query query = _categoriesRef;
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) =>
            CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<String> addCategory(CategoryModel category) async {
    final doc = await _categoriesRef.add(category.toMap());
    return doc.id;
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _categoriesRef.doc(category.id).update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _categoriesRef.doc(id).delete();
  }
}
