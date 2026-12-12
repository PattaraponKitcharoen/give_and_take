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
import '../theme/app_theme.dart';
import '../widgets/ui/empty_state.dart';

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
                decoration: const InputDecoration(
                  hintText: 'ค้นหาชื่อของของฉัน',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
              )
            : const Text('My Listings', style: AppText.title),
        centerTitle: false, // จัดซ้ายตามภาพ
        actions: [
          IconButton(
            tooltip: _searching ? 'ปิดการค้นหา' : 'ค้นหา',
            icon: Icon(
                _searching ? Icons.close_rounded : Icons.search_rounded,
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
          if (snapshot.hasError)
            return const Center(child: Text('เกิดข้อผิดพลาดในการดึงข้อมูล'));
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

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
            if (_selectedFilter == 'In Progress' && status != 'in_progress')
              return false;
            if (_query.isNotEmpty &&
                !doc.title.toLowerCase().contains(_query)) {
              return false;
            }
            return true;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFilterTabs(),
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
                          return _buildItemCard(context, item);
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
        title: 'ไม่พบของที่ค้นหา',
        message: 'ไม่มีของที่ชื่อตรงกับ "${_searchController.text.trim()}"',
      );
    }
    return switch (_selectedFilter) {
      'Active' => const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'ไม่มีของที่กำลังประกาศ',
          message: 'ของที่ลงไว้และยังรอคนมาแลกจะอยู่ตรงนี้',
        ),
      'In Progress' => const EmptyState(
          icon: Icons.handshake_outlined,
          title: 'ยังไม่มีของที่กำลังแลก',
          message: 'เมื่อตอบรับข้อเสนอแล้ว ของชิ้นนั้นจะย้ายมาอยู่ตรงนี้',
        ),
      _ => EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'ยังไม่มีของที่ลงไว้',
          message: 'ลงของที่ไม่ได้ใช้แล้ว เพื่อแลกกับของที่คุณอยากได้',
          actionLabel: 'ลงของชิ้นแรก',
          onAction: () => AddPostScreen.open(context),
        ),
    };
  }

  // 🟢 2. แถบแท็บฟิลเตอร์ (Filter Tabs)
  Widget _buildFilterTabs() {
    const filters = ['All', 'Active', 'In Progress', 'Draft'];
    final draftCount = context.watch<DraftsCubit>().state.drafts.length;
    // Equal-width segments so all four always fit on one line.
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.page, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            for (final filter in filters)
              Expanded(
                child: GestureDetector(
                  key: Key('my-listings-filter-$filter'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 36,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: _selectedFilter == filter
                          ? AppColors.ink
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                          filter == 'Draft' && draftCount > 0
                              ? 'Draft ($draftCount)'
                              : filter,
                          maxLines: 1,
                          style: TextStyle(
                              color: _selectedFilter == filter
                                  ? Colors.white
                                  : AppColors.inkSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                    ),
                  ),
                ),
              ),
          ],
        ),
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
            .where((d) =>
                _query.isEmpty || d.title.toLowerCase().contains(_query))
            .toList();
        if (drafts.isEmpty) {
          return _query.isNotEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'ไม่พบแบบร่างที่ค้นหา',
                  message:
                      'ไม่มีแบบร่างที่ชื่อตรงกับ "${_searchController.text.trim()}"',
                )
              : const EmptyState(
                  icon: Icons.edit_note_rounded,
                  title: 'ยังไม่มีแบบร่าง',
                  message:
                      'ตอนลงของแล้วกดย้อนกลับ เลือก "บันทึกแบบร่าง" ของจะถูกเก็บไว้ที่นี่',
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
    final edited =
        'แก้ไขล่าสุด ${t.day}/${t.month}/${t.year} ${two(t.hour)}:${two(t.minute)}';
    return GestureDetector(
      key: Key('draft-card-${draft.id}'),
      onTap: () => AddPostScreen.open(context, draft: draft),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.hairline.withOpacity(0.6)),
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
                  Text(draft.title.isEmpty ? 'ยังไม่ได้ตั้งชื่อ' : draft.title,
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
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_note_rounded,
                            size: 12, color: AppColors.warning),
                        SizedBox(width: 4),
                        Text('Draft',
                            style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(edited,
                      style: AppText.caption.copyWith(fontSize: 11.5)),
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
                    child: const Icon(Icons.edit_outlined,
                        color: AppColors.ink, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  key: Key('draft-delete-${draft.id}'),
                  onTap: () => _confirmDeleteDraft(context, draft),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.dangerSoft, shape: BoxShape.circle),
                    child: Icon(Icons.delete_outline,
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
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ลบแบบร่าง?'),
        content: const Text('แบบร่างและรูปในแบบร่างนี้จะถูกลบออกจากเครื่อง'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('ยกเลิก',
                  style: TextStyle(color: AppColors.inkSecondary))),
          ElevatedButton(
            key: const Key('draft-delete-confirm'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ลบแบบร่าง',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      context.read<DraftsCubit>().delete(draft.id);
    }
  }

  // 🟢 3. การ์ดแสดงสินค้า (Item Card)
  Widget _buildItemCard(BuildContext context, ListingModel item) {
    final String title = item.title.isEmpty ? 'ไม่มีชื่อสินค้า' : item.title;
    final int coins = item.estimatedCoins;
    final String status = item.status;
    final String thumbnail = item.thumbnailUrl;

    // ตั้งค่าสีและข้อความของ Status Badge
    Color statusBgColor = AppColors.surfaceMuted;
    Color statusTextColor = AppColors.inkSecondary;
    String statusText = 'Draft';
    IconData statusIcon = Icons.insert_drive_file;

    if (status == 'active') {
      statusBgColor = AppColors.successSoft;
      statusTextColor = AppColors.success;
      statusText = 'Active';
      statusIcon = Icons.check_circle;
    } else if (status == 'in_progress') {
      statusBgColor = AppColors.surfaceMuted;
      statusTextColor = AppColors.inkSecondary;
      statusText = 'In Progress';
      statusIcon = Icons.handshake;
    } else if (status == 'banned') {
      statusBgColor = AppColors.dangerSoft;
      statusTextColor = AppColors.danger;
      statusText = 'ถูกระงับ';
      statusIcon = Icons.block_rounded;
    }
    // Why it's suspended, shown under the badge.
    final String? banNote = status != 'banned'
        ? null
        : item.hiddenByUserBan
            ? 'ซ่อนไว้ระหว่างที่บัญชีของคุณถูกระงับ'
            : (item.banReason.isNotEmpty
                ? 'เหตุผล: ${item.banReason}'
                : 'ถูกระงับโดยผู้ดูแลระบบ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline.withOpacity(0.6)),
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
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill)),
                      child: Row(
                        children: [
                          const Icon(Icons.toll_rounded,
                              color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Text('$coins',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('TradeCoins',
                        style: TextStyle(
                            color: AppColors.inkSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          // ปุ่มจัดการ (Edit / Delete). Not while a deal is in progress: the
          // other side agreed to this item as it is, and the rules refuse
          // deleting it until the deal is finished or cancelled.
          if (status == 'in_progress')
            const Tooltip(
              message: 'อยู่ระหว่างแลกเปลี่ยน แก้ไขหรือลบไม่ได้',
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.lock_outline_rounded,
                    color: AppColors.inkTertiary, size: 18),
              ),
            )
          else
            Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                EditListingScreen(itemData: item)));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted, shape: BoxShape.circle),
                    child: const Icon(Icons.edit_outlined,
                        color: AppColors.ink, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _showDeleteConfirmDialog(
                      context, item.listingId, tealColor),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.dangerSoft, shape: BoxShape.circle),
                    child: Icon(Icons.delete_outline,
                        color: AppColors.danger, size: 18),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(
      BuildContext context, String itemId, Color tealColor) {
    showDialog(
      context: context,
      builder: (contextDialog) {
        return AlertDialog(
          title: const Text('ยืนยันการลบ'),
          content: const Text(
              'คุณแน่ใจหรือไม่ที่จะลบสิ่งของชิ้นนี้?\nข้อเสนอที่เกี่ยวข้องทั้งหมดจะถูกยกเลิกด้วย'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(contextDialog),
                child: const Text('ยกเลิก',
                    style: TextStyle(color: AppColors.inkSecondary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  minimumSize: const Size(0, 44)),
              onPressed: () async {
                Navigator.pop(contextDialog);
                try {
                  await context
                      .read<ListingRepository>()
                      .deleteListingAndRelatedData(itemId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                            'ลบสิ่งของและยกเลิกข้อเสนอที่เกี่ยวข้องเรียบร้อย'),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.only(
                            bottom: 20, left: 16, right: 16),
                        backgroundColor: tealColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('เกิดข้อผิดพลาด: $e'),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.only(
                            bottom: 20, left: 16, right: 16),
                        backgroundColor: AppColors.danger,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  }
                }
              },
              child: const Text('ลบสิ่งของ',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
