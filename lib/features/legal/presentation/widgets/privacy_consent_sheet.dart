// ============================================================================
// YO-FREELANCER — MODAL DE ACEPTACIÓN DE AVISO DE PRIVACIDAD POR SERVICIO
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/privacy_notices.dart';

class PrivacyConsentHelper {
  PrivacyConsentHelper._();

  static String _key(PrivacyScope scope) =>
      'privacy_consent_${PrivacyNotices.version}_${scope.name}';

  static Future<DateTime?> getAcceptedAt(PrivacyScope scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(scope));
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  static Future<void> recordAcceptance(PrivacyScope scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(scope), DateTime.now().toIso8601String());
  }

  /// Verifica si el usuario ya aceptó el aviso de privacidad para el [scope]
  /// indicado; si no lo ha aceptado, despliega una hoja informativa clara
  /// requiriendo su consentimiento expreso antes de continuar.
  static Future<bool> ensureAccepted(
    BuildContext context, {
    required PrivacyScope scope,
    String? customTitle,
  }) async {
    final existing = await getAcceptedAt(scope);
    if (existing != null) return true;
    if (!context.mounted) return false;

    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PrivacyConsentSheet(
        scope: scope,
        customTitle: customTitle,
      ),
    );

    if (accepted == true) {
      await recordAcceptance(scope);
      return true;
    }
    return false;
  }
}

class _PrivacyConsentSheet extends StatefulWidget {
  final PrivacyScope scope;
  final String? customTitle;

  const _PrivacyConsentSheet({
    required this.scope,
    this.customTitle,
  });

  @override
  State<_PrivacyConsentSheet> createState() => _PrivacyConsentSheetState();
}

class _PrivacyConsentSheetState extends State<_PrivacyConsentSheet> {
  bool _checked = false;

  String get _title {
    if (widget.customTitle != null) return widget.customTitle!;
    switch (widget.scope) {
      case PrivacyScope.general:
        return 'Aviso de Privacidad Integral';
      case PrivacyScope.serviceContract:
        return 'Aviso de Privacidad del Servicio';
      case PrivacyScope.geolocation:
        return 'Privacidad de Ubicación y Radar GPS';
      case PrivacyScope.socialPost:
        return 'Privacidad en Red Social y YoFans';
      case PrivacyScope.biometricKyc:
        return 'Privacidad Biométrica (KYC)';
    }
  }

  IconData get _icon {
    switch (widget.scope) {
      case PrivacyScope.general:
        return Icons.privacy_tip_rounded;
      case PrivacyScope.serviceContract:
        return Icons.verified_user_rounded;
      case PrivacyScope.geolocation:
        return Icons.my_location_rounded;
      case PrivacyScope.socialPost:
        return Icons.groups_rounded;
      case PrivacyScope.biometricKyc:
        return Icons.face_retouching_natural_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: context.border,
                  borderRadius: AppRadius.pillR,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.accentGreenBg,
                    borderRadius: AppRadius.mdR,
                    border: Border.all(color: context.accentGreen.withValues(alpha: 0.35)),
                  ),
                  child: Icon(_icon, color: context.accentGreen, size: 24),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Protección LFPDPPP · Versión ${PrivacyNotices.version}',
                        style: TextStyle(
                          color: context.accentGreen,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.42,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: AppRadius.lgR,
                    border: Border.all(color: context.border),
                  ),
                  child: Text(
                    PrivacyNotices.summaryForScope(widget.scope),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => context.push(AppRoutes.legalTerms),
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: const Text('Leer Aviso de Privacidad Integral completo'),
              ),
            ),
            CheckboxListTile(
              value: _checked,
              onChanged: (v) => setState(() => _checked = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: context.accentGreen,
              title: Text(
                'He leído y acepto el Aviso de Privacidad y el tratamiento de mis datos para este servicio (${DateFormat('dd/MM/yyyy').format(DateTime.now())}).',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _checked ? () => Navigator.of(context).pop(true) : null,
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text('Aceptar y Continuar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
