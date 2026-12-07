import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/theme/theme_mode_controller.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/screens/legal_terms_screen.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../../../sanctions/presentation/viewmodels/sanction_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Ajustes y Privacidad')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            const _SectionLabel('Apariencia y Visibilidad Solar'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modo Claro recomendado para exteriores bajo el sol (alto contraste esmeralda).',
                      style: context.textTheme.bodySmall?.copyWith(color: context.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ThemeModeSelector(
                      current: themeMode,
                      onChanged: (m) => ref.read(themeModeControllerProvider.notifier).setMode(m),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            const _SectionLabel('Datos personales'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                _tile(context, Icons.person_outline_rounded, 'Editar perfil',
                    () => context.push(AppRoutes.editProfile)),
                const Divider(height: 1, indent: AppSpacing.huge),
                _tile(context, Icons.lock_outline_rounded, 'Usuario y contraseña',
                    () => _showChangePassword(context, ref)),
              ]),
            ),
            const SizedBox(height: AppSpacing.xxl),

            const _SectionLabel('Avisos de Privacidad y Legal (LFPDPPP)'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                _tile(
                  context,
                  Icons.privacy_tip_outlined,
                  'Aviso de Privacidad Integral',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LegalTermsScreen(initialTabIndex: 0)),
                  ),
                ),
                const Divider(height: 1, indent: AppSpacing.huge),
                _tile(
                  context,
                  Icons.gavel_rounded,
                  'Términos de Uso y Restricciones',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LegalTermsScreen(initialTabIndex: 1)),
                  ),
                ),
                const Divider(height: 1, indent: AppSpacing.huge),
                _tile(
                  context,
                  Icons.shield_outlined,
                  'Pagos Escrow y Comisiones',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LegalTermsScreen(initialTabIndex: 2)),
                  ),
                ),
                const Divider(height: 1, indent: AppSpacing.huge),
                _tile(
                  context,
                  Icons.fact_check_outlined,
                  'Mis consentimientos y Derechos ARCO',
                  () => _showConsentStatusDialog(context, ref, user?.id),
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.xxl),

            const _SectionLabel('Soporte'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: _tile(context, Icons.help_outline_rounded, 'Ayuda y Aclaraciones',
                  () => _showHelpDialog(context, ref, user?.id)),
            ),
            const SizedBox(height: AppSpacing.xxl),

            Card(
              clipBehavior: Clip.antiAlias,
              child: _tile(context, Icons.logout_rounded, 'Cerrar sesión', () async {
                await ref.read(authViewModelProvider.notifier).logout();
                if (context.mounted) context.go(AppRoutes.welcome);
              }, color: context.colors.error),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? context.accentGreen),
      title: Text(
        label,
        style: color != null
            ? context.textTheme.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w700)
            : context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: color == null
          ? Icon(Icons.arrow_forward_ios_rounded, size: 13, color: context.textHint)
          : null,
    );
  }

  Future<void> _showConsentStatusDialog(BuildContext context, WidgetRef ref, String? userId) async {
    final generalAt = await PrivacyConsentHelper.getAcceptedAt(PrivacyScope.general);
    final serviceAt = await PrivacyConsentHelper.getAcceptedAt(PrivacyScope.serviceContract);
    final geoAt = await PrivacyConsentHelper.getAcceptedAt(PrivacyScope.geolocation);
    if (!context.mounted) return;

    String fmt(DateTime? dt) =>
        dt == null ? 'Se solicitará al usar el servicio' : 'Aceptado el ${DateFormat('dd/MM/yyyy HH:mm').format(dt)}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Consentimientos y Derechos ARCO'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Versión vigente: ${PrivacyNotices.version}',
                  style: TextStyle(color: ctx.accentGreen, fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 12),
              Text('• Aviso General: ${fmt(generalAt)}', style: ctx.textTheme.bodySmall),
              const SizedBox(height: 6),
              Text('• Contratación y Pagos: ${fmt(serviceAt)}', style: ctx.textTheme.bodySmall),
              const SizedBox(height: 6),
              Text('• Geolocalización y Radar GPS: ${fmt(geoAt)}', style: ctx.textTheme.bodySmall),
              const SizedBox(height: 16),
              Text(
                'Para ejercer tus derechos de Acceso, Rectificación, Cancelación u Oposición (ARCO), '
                'escribe a ${PrivacyNotices.contactEmail} o envía una solicitud directa aquí.',
                style: ctx.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
          if (userId != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showHelpDialog(context, ref, userId, initialReason: 'Solicitud de Derechos ARCO / Privacidad');
              },
              child: const Text('Solicitar ARCO'),
            ),
        ],
      ),
    );
  }

  void _showChangePassword(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva contraseña'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Mínimo 6 caracteres'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final pass = ctrl.text.trim();
              Navigator.pop(ctx);
              if (pass.length < 6) {
                if (context.mounted) {
                  showAppSnackBar(context, 'La contraseña debe tener al menos 6 caracteres', isError: true);
                }
                return;
              }
              final ok = await ref.read(authViewModelProvider.notifier).changePassword(pass);
              if (!context.mounted) return;
              if (ok) {
                showAppSnackBar(context, 'Contraseña actualizada');
              } else {
                final err = ref.read(authViewModelProvider).error;
                showAppErrorDialog(context, title: 'No se pudo actualizar la contraseña', message: err ?? 'Intenta de nuevo más tarde.');
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context, WidgetRef ref, String? userId, {String initialReason = 'Ayuda general'}) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(initialReason),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Describe tu solicitud o duda...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: userId == null
                ? null
                : () async {
                    Navigator.pop(ctx);
                    final ok = await ref.read(sanctionViewModelProvider.notifier)
                        .requestSupportCall(userId, initialReason, message: ctrl.text);
                    if (!context.mounted) return;
                    if (ok) {
                      showAppSnackBar(context, 'Enviamos tu solicitud a soporte');
                    } else {
                      showAppErrorDialog(
                        context,
                        title: 'No se pudo enviar tu solicitud',
                        message: 'Intenta de nuevo más tarde.',
                      );
                    }
                  },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: context.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.1),
      ),
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  final ThemeMode current;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeModeSelector({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ThemeMode>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: ThemeMode.system,
          label: Text('Sistema'),
          icon: Icon(Icons.brightness_auto_rounded, size: 18),
        ),
        ButtonSegment(
          value: ThemeMode.light,
          label: Text('Claro (Sol)'),
          icon: Icon(Icons.wb_sunny_rounded, size: 18),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          label: Text('Oscuro'),
          icon: Icon(Icons.dark_mode_rounded, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
