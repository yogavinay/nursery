import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';

class BannerModel {
  final String id;
  final String imageUrl;
  final String targetCategoryId;
  final int order;
  final bool isActive;

  BannerModel({
    required this.id,
    this.imageUrl = '',
    this.targetCategoryId = '',
    this.order = 0,
    this.isActive = true,
  });

  factory BannerModel.fromMap(Map<String, dynamic> map, String id) {
    return BannerModel(
      id: id,
      imageUrl: map['imageUrl'] ?? '',
      targetCategoryId: map['targetCategoryId'] ?? '',
      order: map['order'] ?? 0,
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'imageUrl': imageUrl,
        'targetCategoryId': targetCategoryId,
        'order': order,
        'isActive': isActive,
      };
}

final bannersProvider = StreamProvider<List<BannerModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('banners')
      .orderBy('order')
      .snapshots()
      .map((s) => s.docs
          .map((d) => BannerModel.fromMap(d.data(), d.id))
          .toList());
});

class BannerManagerScreen extends ConsumerStatefulWidget {
  const BannerManagerScreen({super.key});

  @override
  ConsumerState<BannerManagerScreen> createState() =>
      _BannerManagerScreenState();
}

class _BannerManagerScreenState extends ConsumerState<BannerManagerScreen> {
  void _addBanner() {
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Banner'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            labelText: 'Banner Image URL',
            hintText: 'Paste Cloudinary URL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final url = urlController.text.trim();
              if (url.isEmpty) return;
              await FirebaseFirestore.instance.collection('banners').add({
                'imageUrl': url,
                'targetCategoryId': '',
                'order': 0,
                'isActive': true,
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Banner Manager'),
        backgroundColor: AppColors.secondary,
      ),
      body: bannersAsync.when(
        data: (banners) {
          if (banners.isEmpty) {
            return const Center(child: Text('No banners added'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: banners.length,
            itemBuilder: (_, index) {
              final banner = banners[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.surface,
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: CachedNetworkImage(
                        imageUrl: banner.imageUrl,
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          height: 140,
                          color: AppColors.surfaceVariant,
                          child: const Center(
                              child: Icon(Icons.broken_image, size: 40)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Switch(
                            value: banner.isActive,
                            activeColor: AppColors.primary,
                            onChanged: (v) {
                              FirebaseFirestore.instance
                                  .collection('banners')
                                  .doc(banner.id)
                                  .update({'isActive': v});
                            },
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: AppColors.error),
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('banners')
                                  .doc(banner.id)
                                  .delete();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBanner,
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add_photo_alternate),
      ),
    );
  }
}
