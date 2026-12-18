import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../domain/privacy_consent.dart';
import '../domain/user_model.dart';
import 'birth_date_field.dart';
import 'portrait_avatar.dart';
import 'info_widgets.dart';
import 'privacy_controls.dart';
import 'privacy_notice.dart';
import 'profile_labels.dart';
import 'profile_state.dart';

/// Profile, consents, withdrawal and (when [onDeleteAllData] is given)
/// deletion of every local document. Has no scaffold of its own.
class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({
    super.key,
    this.onOpenOnboarding,
    this.onDeleteAllData,
  });

  final VoidCallback? onOpenOnboarding;

  /// Erases all on-device data; supplied by the app because it spans
  /// features this one does not know about.
  final Future<void> Function()? onDeleteAllData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStateProvider);
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              tokens.space5,
              tokens.space4,
              tokens.space5,
              tokens.space6,
            ),
            children: [
              const _Hero(),
              SizedBox(height: tokens.space5),
              switch (profile) {
                AsyncValue(:final value?) =>
                  value.onboardingCompleted
                      ? _ProfileEditor(key: ValueKey(value.id), user: value)
                      : _SetupMissing(onOpenOnboarding: onOpenOnboarding),
                AsyncError() => SozCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.profileLoadError),
                      SizedBox(height: tokens.space3),
                      OutlinedButton.icon(
                        onPressed: () => ref.invalidate(profileStateProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
                _ => const SizedBox(height: 160, child: LoadingView()),
              },
              SizedBox(height: tokens.space3),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => showPrivacyNotice(context),
                  icon: const Icon(Icons.policy_rounded, size: 20),
                  label: Text(l10n.profileReadNotice),
                ),
              ),
              if (onDeleteAllData case final erase?) ...[
                SizedBox(height: tokens.space5),
                _DeleteAllCard(onDelete: erase),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SozCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [PlanetPalette.teal.light, PlanetPalette.sky.light],
      ),
      padding: EdgeInsets.all(tokens.space5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.profileTitle,
                    style: text.headlineSmall?.copyWith(color: SozPalette.ink),
                  ),
                ),
                SizedBox(height: tokens.space1),
                Text(
                  l10n.profileSubtitle,
                  style: text.bodyMedium?.copyWith(color: SozPalette.ink),
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.space3),
          const ExcludeSemantics(
            child: Icon(
              Icons.verified_user_rounded,
              size: 48,
              color: SozPalette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupMissing extends StatelessWidget {
  const _SetupMissing({required this.onOpenOnboarding});

  final VoidCallback? onOpenOnboarding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileSetupMissingTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.space2),
          Text(l10n.profileSetupMissingBody),
          if (onOpenOnboarding != null) ...[
            SizedBox(height: tokens.space3),
            FilledButton(
              onPressed: onOpenOnboarding,
              child: Text(l10n.profileOpenSetup),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileEditor extends ConsumerStatefulWidget {
  const _ProfileEditor({super.key, required this.user});

  final UserModel user;

  @override
  ConsumerState<_ProfileEditor> createState() => _ProfileEditorState();
}

enum _Outcome { success, failure }

class _ProfileEditorState extends ConsumerState<_ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.displayName);
  late final _birth = TextEditingController(
    text: widget.user.birthDate == null
        ? ''
        : formatBirthDateInput(widget.user.birthDate!),
  );
  late Uint8List? _portrait = widget.user.portraitPng;
  var _birthTouched = false;
  bool _saving = false;
  bool _picking = false;
  String? _portraitError;
  (String, _Outcome)? _message;

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final parsed = parseBirthDate(_birth.text);
    if (parsed.blocksContinue) {
      setState(() => _message = (l10n.profileBirthInvalid, _Outcome.failure));
      return;
    }
    final updateBirthDate =
        _birth.text.trim().isNotEmpty ||
        widget.user.birthDate != null ||
        _birthTouched;
    await _save(
      (state) => state.updatePersonal(
        name: _name.text,
        birthDate: parsed.date,
        updateBirthDate: updateBirthDate,
      ),
      success: l10n.profileNameSaved,
      failure: l10n.profileNameSaveError,
    );
  }

  Future<void> _pickPortrait() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _portraitError = null;
    });
    final previous = _portrait;
    try {
      final result = await pickPortrait();
      if (!mounted) return;
      switch (result) {
        case PortraitCancelled():
          return;
        case PortraitFailed():
          setState(() => _portraitError = context.l10n.profilePortraitError);
          return;
        case PortraitReady(:final png):
          setState(() => _portrait = png);
          try {
            await ref
                .read(profileStateProvider.notifier)
                .updatePortrait(png: png);
          } catch (_) {
            if (!mounted) return;
            setState(() {
              _portrait = previous;
              _portraitError = context.l10n.profilePortraitSaveError;
            });
          }
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _clearPortrait() async {
    if (_saving || _picking) return;
    final previous = _portrait;
    setState(() {
      _portrait = null;
      _portraitError = null;
    });
    try {
      await ref.read(profileStateProvider.notifier).updatePortrait(clear: true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _portrait = previous;
        _portraitError = context.l10n.profilePortraitSaveError;
      });
    }
  }

  Future<void> _confirmWithdrawal() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileWithdrawTitle),
        content: Text(l10n.profileWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('profile-withdraw-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.profileWithdrawConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _save(
      (state) => state.withdrawProfileConsent(),
      success: l10n.profileWithdrawDone,
      failure: l10n.profileWithdrawError,
    );
  }

  Future<void> _save(
    Future<void> Function(ProfileState) update, {
    required String success,
    required String failure,
  }) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await update(ref.read(profileStateProvider.notifier));
      if (mounted) setState(() => _message = (success, _Outcome.success));
    } catch (_) {
      if (mounted) setState(() => _message = (failure, _Outcome.failure));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final user = widget.user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SozCard(
          padding: EdgeInsets.all(tokens.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PortraitAvatar(
                    bytes: _portrait,
                    name: _name.text,
                    size: 64,
                    busy: _picking,
                  ),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName ?? l10n.profileGuestName,
                          style: text.titleLarge,
                        ),
                        SizedBox(height: tokens.space1),
                        Wrap(
                          spacing: tokens.space2,
                          runSpacing: tokens.space1,
                          children: [
                            SozPill(
                              icon: Icons.badge_rounded,
                              label: user.ageGroup!.label(l10n),
                              color: SozPalette.violetDark,
                            ),
                            if (user.birthDate case final born?)
                              SozPill(
                                icon: Icons.cake_rounded,
                                label: l10n.profileBirthSummary(
                                  DateFormat.yMMMMd(
                                    Localizations.localeOf(context)
                                        .languageCode,
                                  ).format(born),
                                  ageInYears(born, DateTime.now()),
                                ),
                                color: SozPalette.sun,
                              )
                            else if (user.ageYears != null)
                              SozPill(
                                icon: Icons.cake_rounded,
                                label: l10n.profileAgeYears(user.ageYears!),
                                color: SozPalette.sun,
                              ),
                            SozPill(
                              icon: user.goal!.icon,
                              label: user.goal!.label(l10n),
                              color: const Color(0xFF0B766B),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.space3),
              Wrap(
                spacing: tokens.space2,
                runSpacing: tokens.space2,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('profile-portrait-pick'),
                    onPressed: _picking || _saving ? null : _pickPortrait,
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: Text(l10n.profilePortraitPick),
                  ),
                  if (_portrait != null)
                    TextButton(
                      key: const ValueKey('profile-portrait-clear'),
                      onPressed: _saving || _picking ? null : _clearPortrait,
                      child: Text(l10n.profilePortraitClear),
                    ),
                ],
              ),
              if (_portraitError case final error?) ...[
                SizedBox(height: tokens.space3),
                Semantics(
                  liveRegion: true,
                  child: InfoCallout(
                    key: const ValueKey('profile-portrait-error'),
                    icon: Icons.error_rounded,
                    text: error,
                    color: SozPalette.danger,
                    background: SozPalette.dangerSoft,
                  ),
                ),
              ],
              SizedBox(height: tokens.space5),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const ValueKey('profile-name'),
                      controller: _name,
                      validator: (input) =>
                          validateDisplayName(input)?.message(l10n),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.profileNameLabel,
                        helperText: l10n.profileNameHelper,
                        helperMaxLines: 3,
                        errorMaxLines: 3,
                      ),
                    ),
                    SizedBox(height: tokens.space3),
                    BirthDateField(
                      controller: _birth,
                      fieldKey: const ValueKey('profile-birth-date'),
                      calendarKey: const ValueKey('profile-birth-calendar'),
                      enabled: !_saving,
                      onChanged: () => setState(() => _birthTouched = true),
                      onSubmitted: _saveName,
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.space3),
              OutlinedButton.icon(
                key: const ValueKey('profile-name-save'),
                onPressed: _saving ? null : _saveName,
                icon: const Icon(Icons.save_rounded),
                label: Text(l10n.profileNameSave),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.space5),
        SectionHeader(title: l10n.profilePrivacyTitle),
        Text(
          l10n.profilePrivacyBody,
          style: text.bodyMedium?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space3),
        PrivacyControls(
          isAdult: user.ageGroup == AgeGroup.adult,
          localAudioAllowed: user.localAudioAllowed,
          speechAnalysisAllowed: user.speechAnalysisAllowed,
          onLocalAudioChanged: _saving
              ? null
              : (allowed) => _save(
                  (state) => state.setLocalAudioAllowed(allowed),
                  success: l10n.profileLocalAudioSaved,
                  failure: l10n.profileLocalAudioError,
                ),
          onSpeechAnalysisChanged: _saving
              ? null
              : (allowed) => _save(
                  (state) => state.setSpeechAnalysisAllowed(allowed),
                  success: l10n.profileAnalysisSaved,
                  failure: l10n.profileAnalysisError,
                ),
        ),
        if (_consentDate(user) case final date?) ...[
          SizedBox(height: tokens.space2),
          Text(
            l10n.profileConsentRecorded(
              DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
                  .format(date.toLocal()),
              PrivacyConsent.currentNoticeVersion,
            ),
            style: text.bodySmall?.copyWith(color: SozPalette.muted),
          ),
        ],
        if (_message case (final message, final outcome)) ...[
          SizedBox(height: tokens.space3),
          Semantics(
            liveRegion: true,
            child: InfoCallout(
              icon: outcome == _Outcome.success
                  ? Icons.check_circle_rounded
                  : Icons.error_rounded,
              text: message,
              color: outcome == _Outcome.success
                  ? SozPalette.success
                  : SozPalette.danger,
              background: outcome == _Outcome.success
                  ? SozPalette.successSoft
                  : SozPalette.dangerSoft,
            ),
          ),
        ],
        SizedBox(height: tokens.space5),
        SozCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.profileWithdrawSectionTitle, style: text.titleMedium),
              SizedBox(height: tokens.space1),
              Text(
                l10n.profileWithdrawSectionBody,
                style: text.bodyMedium?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space3),
              OutlinedButton.icon(
                key: const ValueKey('profile-withdraw'),
                onPressed: _saving ? null : _confirmWithdrawal,
                icon: const Icon(Icons.undo_rounded),
                label: Text(l10n.profileWithdrawAction),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static DateTime? _consentDate(UserModel user) {
    for (final decision in user.consent.decisions.reversed) {
      if (decision.kind == ConsentKind.localProfile) {
        return decision.accepted ? decision.recordedAt : null;
      }
    }
    return null;
  }
}

class _DeleteAllCard extends StatefulWidget {
  const _DeleteAllCard({required this.onDelete});

  final Future<void> Function() onDelete;

  @override
  State<_DeleteAllCard> createState() => _DeleteAllCardState();
}

class _DeleteAllCardState extends State<_DeleteAllCard> {
  bool _deleting = false;
  bool _failed = false;

  Future<void> _confirm() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: SozPalette.danger,
          size: 36,
        ),
        title: Text(l10n.profileDeleteAllConfirmTitle),
        content: Text(l10n.profileDeleteAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('profile-delete-all-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: SozPalette.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.profileDeleteAllConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _deleting = true;
      _failed = false;
    });
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await widget.onDelete();
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.profileDeleteAllDone)),
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SozCard(
      color: SozPalette.dangerSoft,
      borderColor: SozPalette.danger.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Icons.delete_forever_rounded,
                  color: SozPalette.danger,
                ),
              ),
              SizedBox(width: tokens.space2),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.profileDeleteAllTitle,
                    style: text.titleMedium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space2),
          Text(l10n.profileDeleteAllBody),
          if (_failed) ...[
            SizedBox(height: tokens.space3),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.profileDeleteAllError,
                style: text.bodyMedium?.copyWith(
                  color: SozPalette.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          SizedBox(height: tokens.space3),
          FilledButton.icon(
            key: const ValueKey('profile-delete-all'),
            style: FilledButton.styleFrom(
              backgroundColor: SozPalette.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: _deleting ? null : _confirm,
            icon: _deleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.delete_forever_rounded),
            label: Text(l10n.profileDeleteAllAction),
          ),
        ],
      ),
    );
  }
}
