import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/offer/offer_cubit.dart';
import '../cubits/offer/offer_state.dart';
import '../models/listing_model.dart';
import '../screens/chat_screen.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import 'ui/app_sheet.dart';
import 'ui/primary_button.dart';

/// Minimum and maximum reason length, matching requestGiveaway's checks.
const kRequestReasonMin = 5;
const kRequestReasonMax = 300;

/// "ขอรับ" sheet for a giveaway item: the requester writes why they'd like
/// it, and on success the new chat with the owner opens.
Future<void> showGiveawayRequestSheet(
    BuildContext context, ListingModel listing) {
  return showAppSheet(
    context,
    builder: (_) => _GiveawayRequestSheet(listing: listing),
  );
}

class _GiveawayRequestSheet extends StatefulWidget {
  final ListingModel listing;
  const _GiveawayRequestSheet({required this.listing});

  @override
  State<_GiveawayRequestSheet> createState() => _GiveawayRequestSheetState();
}

class _GiveawayRequestSheetState extends State<_GiveawayRequestSheet> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _send() {
    final reason = _reason.text.trim();
    if (reason.length < kRequestReasonMin) {
      setState(() => _error = context.l10n.requestReasonTooShort);
      return;
    }
    setState(() => _error = null);
    FocusScope.of(context).unfocus();
    context
        .read<OfferCubit>()
        .requestGiveaway(widget.listing.listingId, reason);
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    return BlocConsumer<OfferCubit, OfferState>(
      listener: (context, state) {
        if (state is GiveawayRequestSent) {
          final navigator = Navigator.of(context);
          navigator.pop();
          navigator.push(MaterialPageRoute(
              builder: (_) => ChatScreen(roomId: state.roomId)));
        } else if (state is OfferError) {
          setState(() => _error = state.error);
        }
      },
      builder: (context, state) {
        final sending = state is OfferSubmitting;
        return SheetFrame(
          title: context.l10n.requestSheetTitle,
          subtitle: context.l10n.requestSheetSubtitle,
          footer: SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              key: const Key('send-request'),
              onPressed: sending ? null : _send,
              isLoading: sending,
              color: AppColors.giveaway,
              icon: Icons.volunteer_activism_rounded,
              child: Text(context.l10n.sendRequest),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        width: 52,
                        height: 52,
                        color: AppColors.surfaceMuted,
                        child: listing.thumbnailUrl.isNotEmpty
                            ? Image.network(listing.thumbnailUrl,
                                fit: BoxFit.cover)
                            : const Icon(Icons.image_outlined,
                                color: AppColors.inkTertiary),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(listing.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.subtitle),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('request-reason'),
                  controller: _reason,
                  maxLines: 4,
                  minLines: 3,
                  maxLength: kRequestReasonMax,
                  textInputAction: TextInputAction.newline,
                  style: AppText.body,
                  decoration: InputDecoration(
                    labelText: context.l10n.requestReason,
                    hintText: context.l10n.requestReasonHint,
                    alignLabelWithHint: true,
                    errorText: _error,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                Text(context.l10n.requestLimitNote, style: AppText.caption),
              ],
            ),
          ),
        );
      },
    );
  }
}
