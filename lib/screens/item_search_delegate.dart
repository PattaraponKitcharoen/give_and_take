import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import '../repositories/listing_repository.dart';
import 'item_detail_screen.dart';
import '../models/listing_model.dart';
import '../theme/app_theme.dart';
import '../utils/listing_search.dart';
import '../l10n/l10n.dart';

class ItemSearchDelegate extends SearchDelegate<String> {
  final Color tealColor = AppColors.primary;

  // เปลี่ยนคำใบ้ในช่องค้นหา
  @override
  String get searchFieldLabel => L10n.t.searchFieldLabel;

  // One listings stream for the whole search session, made on first use.
  // Building a new one on every keystroke re-opened the Firestore listener
  // (and re-read every active listing) each time the query changed.
  Stream<List<ListingModel>>? _listings;
  List<ListingModel>? _latest;

  // ปุ่มด้านขวาของช่องค้นหา (ปุ่ม X สำหรับล้างคำ)
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear, color: AppColors.inkTertiary),
          onPressed: () {
            query = ''; // ล้างข้อความ
          },
        ),
    ];
  }

  // ปุ่มด้านซ้ายของช่องค้นหา (ปุ่ม Back กลับหน้าเดิม)
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded,
          color: AppColors.inkTertiary),
      onPressed: () {
        close(context, ''); // ปิดหน้าต่างค้นหา
      },
    );
  }

  // สิ่งที่แสดงเมื่อผู้ใช้กดปุ่ม 'ค้นหา' หรือ 'Enter' บนคีย์บอร์ด
  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 80, color: AppColors.hairline),
            const SizedBox(height: 16),
            Text(context.l10n.searchHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.inkTertiary, fontSize: 16)),
          ],
        ),
      );
    }
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final currentUserId = context.read<AuthRepository>().currentUser?.uid;
    _listings ??=
        context.read<ListingRepository>().getAllActiveListingsStream();
    return StreamBuilder<List<ListingModel>>(
      stream: _listings,
      // Switching between suggestions and results starts a new builder;
      // show what we already have instead of a spinner.
      initialData: _latest,
      builder: (context, snapshot) {
        if (snapshot.hasData) _latest = snapshot.data;
        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(context.l10n.loadError));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(context.l10n.noItemsInSystem));
        }

        final filteredDocs = searchListings(snapshot.data!, query,
            excludeOwnerId: currentUserId);

        if (filteredDocs.isEmpty) {
          return Center(
            child: Text(context.l10n.noResultsFor(query),
                style: const TextStyle(
                    color: AppColors.inkTertiary, fontSize: 16)),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final item = filteredDocs[index];
            final title = item.title;
            final coins = item.estimatedCoins;
            final thumbnail = item.thumbnailUrl;

            return InkWell(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ItemDetailScreen(listing: item)));
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.hairline,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: thumbnail.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    Image.network(thumbnail, fit: BoxFit.cover))
                            : const Center(
                                child: Icon(Icons.image,
                                    size: 40, color: Colors.black12)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(
                                  item.isGiveaway
                                      ? Icons.volunteer_activism_rounded
                                      : Icons.monetization_on,
                                  size: 14,
                                  color: item.isGiveaway
                                      ? AppColors.giveaway
                                      : tealColor),
                              const SizedBox(width: 4),
                              Text(
                                item.isGiveaway
                                    ? context.l10n.free
                                    : context.l10n.coinsCount('$coins'),
                                style: TextStyle(
                                    color: item.isGiveaway
                                        ? AppColors.giveaway
                                        : tealColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
