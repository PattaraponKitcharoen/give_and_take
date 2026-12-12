import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/account/delete_account_cubit.dart';
import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// What gets deleted and what stays, then a fresh sign-in (password or
/// Google) and typing the confirm word before the account is deleted.
class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DeleteAccountCubit(authRepository: context.read<AuthRepository>()),
      child: const _DeleteAccountView(),
    );
  }
}


class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(_refresh);
    _confirm.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DeleteAccountCubit>();
    final usesPassword = cubit.provider == 'password';
    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.step == DeleteAccountStep.failed) {
          messenger.showSnackBar(SnackBar(
              content: Text(state.message ?? context.l10n.deleteAccountFailed),
              behavior: SnackBarBehavior.floating));
        } else if (state.step == DeleteAccountStep.done) {
          // Signed out: the root already shows the login screen underneath.
          Navigator.of(context).popUntil((route) => route.isFirst);
          messenger.showSnackBar(SnackBar(
              content: Text(context.l10n.accountDeleted),
              behavior: SnackBarBehavior.floating));
        }
      },
      builder: (context, state) {
        final working = state.step == DeleteAccountStep.working ||
            state.step == DeleteAccountStep.done;
        final ready = _confirm.text.trim().toUpperCase() ==
                context.l10n.deleteConfirmWord.toUpperCase() &&
            (!usesPassword || _password.text.isNotEmpty) &&
            !working;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(context.l10n.deleteAccount, style: AppText.title),
            backgroundColor: AppColors.background,
          ),
          // A short form, so build all of it: a lazy ListView dropped the
          // fields below the on-screen keyboard while it was open.
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _card(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    children: [
                      Row(children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.danger),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(context.l10n.deleteIrreversible,
                                style: const TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w600))),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _card(children: [
                    Text(context.l10n.willBeDeleted, style: AppText.overlineFor(context)),
                    const SizedBox(height: 8),
                    ..._bullets([
                      context.l10n.delPersonal,
                      context.l10n.delListings,
                      context.l10n.delWants,
                      context.l10n.delOffers,
                      context.l10n.delCoins,
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  _card(children: [
                    Text(context.l10n.willBeKept, style: AppText.overlineFor(context)),
                    const SizedBox(height: 8),
                    ..._bullets([
                      context.l10n.keptChats,
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.deleteNotes,
                    style: AppText.caption,
                  ),
                  const SizedBox(height: 24),
                  if (usesPassword) ...[
                    TextField(
                      key: const Key('delete-password'),
                      controller: _password,
                      obscureText: true,
                      enabled: !working,
                      decoration:
                          InputDecoration(labelText: context.l10n.currentPassword),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    key: const Key('delete-confirm'),
                    controller: _confirm,
                    enabled: !working,
                    decoration: InputDecoration(
                        labelText: context.l10n.typeToConfirm(context.l10n.deleteConfirmWord)),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('delete-submit'),
                    onPressed: ready
                        ? () {
                            FocusScope.of(context).unfocus();
                            cubit.delete(
                                password: usesPassword ? _password.text : null);
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                    child: working
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white))
                        : Text(switch (cubit.provider) {
                            'password' => context.l10n.deletePermanently,
                            'apple.com' => context.l10n.confirmAppleDelete,
                            _ => context.l10n.confirmGoogleDelete,
                          }),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _card({required List<Widget> children, Color? color}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color ?? AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: color == null ? AppShadows.raised : null,
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  List<Widget> _bullets(List<String> items) => [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  ', style: AppText.body),
              Expanded(child: Text(item, style: AppText.body)),
            ]),
          ),
      ];
}
