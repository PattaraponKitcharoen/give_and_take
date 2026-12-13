import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import '../repositories/listing_repository.dart';
import '../models/listing_model.dart';
import 'dart:io';
import '../cubits/drafts/drafts_cubit.dart';
import '../cubits/drafts/drafts_state.dart';
import '../models/listing_draft.dart';
import 'add_post_screen.dart';
import 'edit_listing_screen.dart';
import '../widgets/ui/skeleton.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_dialog.dart';
import '../widgets/ui/segmented_filter_bar.dart';
import '../widgets/ui/empty_state.dart';
import '../widgets/ui/coach_tour.dart';
import '../onboarding/tours.dart';
import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/l10n.dart';

class MyListingScreen extends StatefulWidget {
  const MyListingScreen({super.key});

  @override
  State<MyListingScreen> createState() => _MyListingScreenState();
}

class _MyListingScreenState extends State<MyListingScreen> {
  String get currentUserId =>
      context.read<AuthRepository>().currentUser?.uid ?? '';
  final Color tealColor = AppColors.primary;
  final Color bgColor = AppColors.background;

  // ตัวแปรเก็บสถานะแท็บที่เลือก
  String _selectedFilter = 'All';

  // Search by title: the app bar turns into a search field.
  bool _searching = false;
  final _searchController = TextEditingController();
  String get _query => _searchController.text.trim().toLowerCase();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: _searching
            ? TextField(
                key: const Key('my-listings-search'),
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                style: AppText.body,
                decoration: InputDecoration(
                  hintText: context.l10n.searchMyItems,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
              )
            : Text(context.l10n.myListings, style: AppText.title),
        centerTitle: false,
        titleSpacing: AppSpace.page,
        actions: [
          IconButton(
            tooltip:
                _searching ? context.l10n.closeSearch : context.l10n.search,
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded,
                color: AppColors.ink),
            onPressed: _searching
                ? _closeSearch
                : () => setState(() => _searching = true),
          ),
        ],
      ),
      body: StreamBuilder<List<ListingModel>>(
        stream:
            context.read<ListingRepository>().getUserListings(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(context.l10n.fetchError));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ListRowSkeleton(leadingSize: 72);
          }

          final docs = snapshot.data ?? [];

          final validDocs = docs.where((doc) {
            final status = doc.status;
            return status == 'active' ||
                status == 'in_progress' ||
                status == 'banned';
          }).toList();

          var filteredDocs = validDocs.where((doc) {
            final status = doc.status;
            if (_selectedFilter == 'Active' && status != 'active') return false;
            if (_selectedFilter == 'In Progress' && status != 'in_progress') {
              return false;
            }
            if (_query.isNotEmpty &&
                !doc.title.toLowerCase().contains(_query)) {
              return false;
            }
            return true;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CoachTarget(id: 'listings.filters', child: _buildFilterTabs()),
              if (_selectedFilter == 'Draft')
                Expanded(child: _buildDraftList())
              else
                Expanded(
                  child: filteredDocs.isEmpty
                      ? _buildListingsEmpty(context)
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                              AppSpace.page,
                              8,
                              AppSpace.page,
                              16 + MediaQuery.paddingOf(context).bottom),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            final item = filteredDocs[index];
                            final card = _buildItemCard(context, item);
                            return index == 0
                                ? FirstCardTip(
                                    id: 'listings.firstItem',
                                    guide: Guide.tipListingsItem,
                                    child: card)
                                : card;
                          },
                        ),
                ),
            ],
          );
        },
      ),
    );
  }

  // Empty list: a first-listing prompt, or a hint for the filter/search.
  Widget _buildListingsEmpty(BuildContext context) {
    if (_query.isNotEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: context.l10n.noSearchItems,
        message: context.l10n.noItemNamed(_searchController.text.trim()),
      );
    }
    return switch (_selectedFilter) {
      'Active' => EmptyState(
          icon: Icons.storefront_outlined,
          title: context.l10n.noActiveListings,
          message: context.l10n.noActiveListingsHint,
        ),
      'In Progress' => EmptyState(
          icon: Icons.handshake_outlined,
          title: context.l10n.noInProgress,
          message: context.l10n.noInProgressHint,
        ),
      _ => EmptyState(
          icon: Icons.inventory_2_outlined,
          title: context.l10n.noListingsYet,
          message: context.l10n.noListingsYetHint,
          actionLabel: context.l10n.postFirstItem,
          onAction: () => AddPostScreen.open(context),
        ),
    };
  }

  // 🟢 2. แถบแท็บฟิลเตอร์ (Filter Tabs)
  Widget _buildFilterTabs() {
    const filters = ['All', 'Active', 'In Progress', 'Draft'];
    final draftCount = context.watch<DraftsCubit>().state.drafts.length;
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.page, vertical: 8),
      child: SegmentedFilterBar(
        filters: filters,
        selected: _selectedFilter,
        keyPrefix: 'my-listings-filter',
        labelFor: (filter) => switch (filter) {
          'Draft' when draftCount > 0 =>
            context.l10n.draftWithCount(draftCount),
          'Draft' => context.l10n.statusDraft,
          'Active' => context.l10n.statusActive,
          'In Progress' => context.l10n.statusInProgress,
          _ => context.l10n.filterAll,
        },
        onSelected: (filter) => setState(() => _selectedFilter = filter),
      ),
    );
  }

  /// Unposted listings kept on this device; tap one to carry on with it.
  Widget _buildDraftList() {
    return BlocBuilder<DraftsCubit, DraftsState>(
      builder: (context, state) {
        if (!state.loaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final drafts = state.drafts
            .where(
                (d) => _query.isEmpty || d.title.toLowerCase().contains(_query))
            .toList();
        if (drafts.isEmpty) {
          return _query.isNotEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: context.l10n.noDraftFound,
                  message:
                      context.l10n.noDraftNamed(_searchController.text.trim()),
                )
              : EmptyState(
                  icon: Icons.edit_note_rounded,
                  title: context.l10n.noDrafts,
                  message: context.l10n.noDraftsHint,
                );
        }
        return ListView.builder(
          padding: EdgeInsets.fromLTRB(AppSpace.page, 8, AppSpace.page,
              16 + MediaQuery.paddingOf(context).bottom),
          itemCount: drafts.length,
          itemBuilder: (context, index) =>
              _buildDraftCard(context, drafts[index]),
        );
      },
    );
  }

  Widget _buildDraftCard(BuildContext context, ListingDraft draft) {
    final cover = draft.coverPath;
    final t = draft.updatedAt;
    String two(int n) => n.toString().padLeft(2, '0');
    final edited = context.l10n.lastEdited(
        '${t.day}/${t.month}/${t.year} ${two(t.hour)}:${two(t.minute)}');
    return GestureDetector(
      key: Key('draft-card-${draft.id}'),
      onTap: () => AddPostScreen.open(context, draft: draft),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
          boxShadow: AppShadows.raised,
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              child: cover != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.file(File(cover), fit: BoxFit.cover))
                  : const Center(
                      child: Icon(Icons.image,
                          color: AppColors.inkTertiary, size: 30)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      draft.title.isEmpty
                          ? context.l10n.untitledDraft
                          : draft.title,
                      style: AppText.subtitle.copyWith(
                          fontSize: 15,
                          color: draft.title.isEmpty
                              ? AppColors.inkTertiary
                              : null),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_note_rounded,
                            size: 12, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text(context.l10n.statusDraft,
                            style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(edited, style: AppText.caption.copyWith(fontSize: 11.5)),
                ],
              ),
            ),
            Column(
              children: [
                GestureDetector(
                  onTap: () => AddPostScreen.open(context, draft: draft),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted, shape: BoxShape.circle),
                    child: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.ink, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  key: Key('draft-delete-${draft.id}'),
                  onTap: () => _confirmDeleteDraft(context, draft),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                        color: AppColors.dangerSoft, shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline,
                        color: AppColors.danger, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteDraft(
      BuildContext context, ListingDraft draft) async {
    final yes = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.l10n.deleteDraftTitle,
      message: context.l10n.deleteDraftMessage,
      confirmLabel: context.l10n.deleteDraft,
      destructive: true,
      confirmKey: const Key('draft-delete-confirm'),
    );
    if (yes == true && context.mounted) {
      context.read<DraftsCubit>().delete(draft.id);
    }
  }

  // 🟢 3. การ์ดแสดงสินค้า (Item Card)
  Widget _buildItemCard(BuildContext context, ListingModel item) {
    final String title =
        item.title.isEmpty ? context.l10n.untitledListing : item.title;
    final int coins = item.estimatedCoins;
    final String status = item.status;
    final String thumbnail = item.thumbnailUrl;

    // ตั้งค่าสีและข้อความของ Status Badge
    Color statusBgColor = AppColors.surfaceMuted;
    Color statusTextColor = AppColors.inkSecondary;
    String statusText = context.l10n.statusDraft;
    IconData statusIcon = Icons.insert_drive_file;

    if (status == 'active') {
      statusBgColor = AppColors.successSoft;
      statusTextColor = AppColors.success;
      statusText = context.l10n.statusActive;
      statusIcon = Icons.check_circle;
    } else if (status == 'in_progress') {
      statusBgColor = AppColors.surfaceMuted;
      statusTextColor = AppColors.inkSecondary;
      statusText = context.l10n.statusInProgress;
      statusIcon = Icons.handshake;
    } else if (status == 'banned') {
      statusBgColor = AppColors.dangerSoft;
      statusTextColor = AppColors.danger;
      statusText = context.l10n.statusBanned;
      statusIcon = Icons.block_rounded;
    }
    // Why it's suspended, shown under the badge.
    final String? banNote = status != 'banned'
        ? null
        : item.hiddenByUserBan
            ? context.l10n.hiddenWhileBanned
            : (item.banReason.isNotEmpty
                ? context.l10n.reasonWithText(item.banReason)
                : context.l10n.bannedByAdmin);

    void openEdit() => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => EditListingScreen(itemData: item)));

    // The whole card opens the edit page, except while a deal is running.
    return GestureDetector(
      key: Key('listing-card-${item.listingId}'),
      behavior: HitTestBehavior.opaque,
      onTap: status == 'in_progress' ? null : openEdit,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
          boxShadow: AppShadows.raised,
        ),
        child: Row(
          children: [
            // รูปภาพ
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              child: thumbnail.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.network(thumbnail, fit: BoxFit.cover))
                  : const Center(
                      child: Icon(Icons.image,
                          color: AppColors.inkTertiary, size: 30)),
            ),
            const SizedBox(width: 16),
            // รายละเอียด
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppText.subtitle.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  // ป้ายสถานะ
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusTextColor),
                        const SizedBox(width: 4),
                        Text(statusText,
                            style: TextStyle(
                                color: statusTextColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (banNote != null) ...[
                    const SizedBox(height: 4),
                    Text(banNote,
                        style: AppText.caption
                            .copyWith(color: AppColors.danger, fontSize: 11.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 6),
                  // ป้ายราคาเหรียญ
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            gradient: item.isGiveaway
                                ? AppGradients.of(AppColors.giveaway)
                                : AppGradients.primary,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill)),
                        child: Row(
                          children: [
                            Icon(
                                item.isGiveaway
                                    ? Icons.volunteer_activism_rounded
                                    : Icons.toll_rounded,
                                color: Colors.white,
                                size: 12),
                            const SizedBox(width: 4),
                            Text(item.isGiveaway ? context.l10n.free : '$coins',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      if (!item.isGiveaway) ...[
                        const SizedBox(width: 6),
                        Text(context.l10n.coinsUnit,
                            style: const TextStyle(
                                color: AppColors.inkSecondary, fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // ปุ่มจัดการ (Edit / Delete). Not while a deal is in progress: the
            // other side agreed to this item as it is, and the rules refuse
            // deleting it until the deal is finished or cancelled.
            if (status == 'in_progress')
              Tooltip(
                message: context.l10n.inTradeLocked,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.lock_outline_rounded,
                      color: AppColors.inkTertiary, size: 18),
                ),
              )
            else
              Column(
                children: [
                  GestureDetector(
                    onTap: openEdit,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: AppColors.surfaceMuted,
                          shape: BoxShape.circle),
                      child: const Icon(Icons.chevron_right_rounded,
                          color: AppColors.ink, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showDeleteConfirmDialog(
                        context, item.listingId, tealColor),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: AppColors.dangerSoft, shape: BoxShape.circle),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.danger, size: 18),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmDialog(
      BuildContext context, String itemId, Color tealColor) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.l10n.deleteItemTitle,
      message: context.l10n.deleteItemMessage,
      confirmLabel: context.l10n.deleteItem,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await context
          .read<ListingRepository>()
          .deleteListingAndRelatedData(itemId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.t.itemDeletedOffersCancelled),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
            backgroundColor: tealColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.t.errorWithDetail('$e')),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
            backgroundColor: AppColors.danger,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}
