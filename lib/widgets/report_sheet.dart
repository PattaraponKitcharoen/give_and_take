import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/report/report_cubit.dart';
import '../repositories/auth_repository.dart';
import '../repositories/report_repository.dart';
import '../theme/app_theme.dart';
import 'ui/app_sheet.dart';
import 'ui/primary_button.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';

// Stored (and read by admins) in Thai; shown with optionLabel.
const _reasons = {
  ReportTarget.listing: [
    'ของผิดกฎหมายหรือต้องห้าม',
    'ของปลอม / ละเมิดลิขสิทธิ์',
    'รูปหรือรายละเอียดไม่ตรงกับของจริง',
    'หลอกลวง / ชวนโอนเงินนอกแอป',
    'สแปม / ลงซ้ำ',
    'อื่นๆ',
  ],
  ReportTarget.user: [
    'โกง / หลอกลวง',
    'ไม่มาตามนัดหรือเบี้ยวดีล',
    'คุกคาม / ใช้คำหยาบ',
    'บัญชีปลอม / แอบอ้างเป็นคนอื่น',
    'อื่นๆ',
  ],
  ReportTarget.chat: [
    'คุกคาม / ใช้คำหยาบ',
    'ชวนโอนเงินหรือทำธุรกรรมนอกแอป',
    'ส่งเนื้อหาไม่เหมาะสม',
    'สแปม',
    'อื่นๆ',
  ],
};

String _title(BuildContext context, ReportTarget type) => switch (type) {
      ReportTarget.listing => context.l10n.reportListingTitle,
      ReportTarget.user => context.l10n.reportUserTitle,
      ReportTarget.chat => context.l10n.reportChatTitle,
    };

/// Opens the report sheet for a listing, user or chat room.
void showReportSheet(BuildContext context,
    {required ReportTarget type, required String targetId}) {
  final reporterId = context.read<AuthRepository>().currentUser?.uid;
  if (reporterId == null) return;
  showAppSheet(
    context,
    builder: (_) => BlocProvider(
      create: (_) => ReportCubit(
        repository: context.read<ReportRepository>(),
        reporterId: reporterId,
        type: type,
        targetId: targetId,
      ),
      child: _ReportSheet(type: type),
    ),
  );
}

class _ReportSheet extends StatefulWidget {
  final ReportTarget type;
  const _ReportSheet({required this.type});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _detail = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportCubit, ReportState>(
        listener: (context, state) {
          if (state.step == ReportStep.failed) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.l10n.reportSendFailed)));
          }
        },
        builder: (context, state) {
          switch (state.step) {
            case ReportStep.checking:
              return const SheetFrame(
                child: SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator())),
              );
            case ReportStep.alreadyReported:
              return _done(context.l10n.reportAlreadyTitle,
                  context.l10n.reportAlreadyBody);
            case ReportStep.sent:
              return _done(context.l10n.reportSentTitle,
                  context.l10n.reportSentBody);
            default:
              return SheetFrame(
                title: _title(context, widget.type),
                subtitle: context.l10n.reportAnonymous,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                  child: _form(context, state.step == ReportStep.submitting),
                ),
              );
          }
        },
    );
  }

  Widget _form(BuildContext context, bool submitting) {
    final reasons = _reasons[widget.type]!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioGroup<String>(
          groupValue: _reason,
          onChanged: (v) {
            if (!submitting) setState(() => _reason = v);
          },
          child: Column(
            children: [
              for (final r in reasons)
                RadioListTile<String>(
                  value: r,
                  enabled: !submitting,
                  title: Text(optionLabel(context, r), style: AppText.body),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _detail,
          maxLength: 500,
          maxLines: 3,
          minLines: 1,
          enabled: !submitting,
          decoration: InputDecoration(
              hintText: context.l10n.reportDetailHint),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            color: AppColors.danger,
            isLoading: submitting,
            onPressed: _reason == null
                ? null
                : () => context
                    .read<ReportCubit>()
                    .submit(_reason!, _detail.text),
            child: Text(context.l10n.sendReport),
          ),
        ),
      ],
    );
  }

  Widget _done(String title, String body) {
    return SheetFrame(
        child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        const Icon(Icons.check_circle_rounded,
            color: AppColors.success, size: 48),
        const SizedBox(height: 12),
        Text(title, style: AppText.title),
        const SizedBox(height: 6),
        Text(body, style: AppText.bodySecondary, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.hairline),
            ),
            child: Text(context.l10n.close),
          ),
        ),
      ],
    )));
  }
}
