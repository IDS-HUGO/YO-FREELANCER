import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../../shared/widgets/app_alert_dialog.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/screens/legal_terms_screen.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../../domain/entities/user_entity.dart';
import '../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  UserType? _selectedType;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _acceptedPrivacy = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _openPrivacyTerms() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const LegalTermsScreen(requireAcceptance: true),
      ),
    );
    if (result == true && mounted) {
      setState(() => _acceptedPrivacy = true);
    }
  }

  Future<void> _submit() async {
    if (_selectedType == null) {
      showAppSnackBar(context, 'Selecciona tu modo inicial (YOER o Cliente)', isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedPrivacy) {
      showAppSnackBar(
        context,
        'Debes aceptar el Aviso de Privacidad y los Términos de Uso para registrarte.',
        isError: true,
      );
      return;
    }

    await PrivacyConsentHelper.recordAcceptance(PrivacyScope.general);
    await PrivacyConsentHelper.recordAcceptance(PrivacyScope.serviceContract);

    await ref.read(authViewModelProvider.notifier).register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      username: _usernameCtrl.text.trim().replaceAll('@', ''),
      fullName: _nameCtrl.text.trim(),
      userType: _selectedType!,
      phoneNumber: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);

    ref.listen<AuthState>(authViewModelProvider, (previous, next) {
      if (!mounted) return;
      if (next.error != null && next.error != previous?.error) {
        AppAlertDialog.show(
          context,
          type: AlertType.error,
          title: 'No se pudo crear la cuenta',
          message: next.error!,
        );
        ref.read(authViewModelProvider.notifier).clearError();
      }

      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        final isPendingConfirmation = !next.isAuthenticated;
        AppAlertDialog.show(
          context,
          type: isPendingConfirmation ? AlertType.warning : AlertType.success,
          title: isPendingConfirmation ? 'Confirmación Pendiente' : '¡Registro Exitoso!',
          message: next.successMessage!,
          actionLabel: isPendingConfirmation ? 'Entendido' : 'Ir a Inicio',
          onAction: () {
            ref.read(authViewModelProvider.notifier).clearSuccess();
            if (isPendingConfirmation) {
              context.go(AppRoutes.login);
            }
          },
        );
      }
    });

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.lg),
                IconButton(
                  onPressed: () => context.go(AppRoutes.welcome),
                  style: IconButton.styleFrom(
                    side: BorderSide(color: context.border),
                  ),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text('Crear\ncuenta',
                    style: context.textTheme.displaySmall?.copyWith(height: 1.15)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Elige cómo iniciar (podrás cambiar entre Cliente y YOER en cualquier momento)',
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Tipo de usuario
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<UserType>(
                    segments: const [
                      ButtonSegment(
                        value: UserType.yoer,
                        label: Text('YOER (Ofrecer)'),
                        icon: Text('🔧'),
                      ),
                      ButtonSegment(
                        value: UserType.client,
                        label: Text('Cliente (Contratar)'),
                        icon: Text('🛒'),
                      ),
                    ],
                    selected: _selectedType == null ? const {} : {_selectedType!},
                    emptySelectionAllowed: true,
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) => setState(
                      () => _selectedType = selection.isEmpty ? null : selection.first,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _selectedTypeDescription,
                    key: ValueKey(_selectedType),
                    style: TextStyle(
                      color: context.accentGreen,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                _field(_nameCtrl,     'NOMBRE COMPLETO',     'Juan Pérez',          Icons.person_outline_rounded),
                const SizedBox(height: AppSpacing.lg),
                _field(_usernameCtrl, 'USUARIO (@)',         'tu_usuario',          Icons.alternate_email_rounded),
                const SizedBox(height: AppSpacing.lg),
                _field(_emailCtrl,    'CORREO ELECTRÓNICO',  'correo@email.com',    Icons.mail_outline_rounded,
                    type: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Campo requerido';
                      if (!v.contains('@')) return 'Correo inválido';
                      return null;
                    }),
                const SizedBox(height: AppSpacing.lg),
                _field(_phoneCtrl,    'TELÉFONO (CIFRADO OPCIONAL)', '+52 55 1234 5678', Icons.phone_outlined,
                    type: TextInputType.phone, required: false),
                const SizedBox(height: AppSpacing.lg),
                _passwordField(),
                const SizedBox(height: AppSpacing.lg),
                _confirmField(),
                const SizedBox(height: AppSpacing.xl),

                // Aceptación obligatoria de Aviso de Privacidad LFPDPPP
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: AppRadius.lgR,
                    border: Border.all(
                      color: _acceptedPrivacy ? context.accentGreen : context.border,
                      width: _acceptedPrivacy ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        value: _acceptedPrivacy,
                        onChanged: (v) => setState(() => _acceptedPrivacy = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        activeColor: context.accentGreen,
                        title: Text(
                          'He leído y acepto el Aviso de Privacidad Integral (LFPDPPP) y los Términos de Uso de YO FREELANCER.',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: InkWell(
                          onTap: _openPrivacyTerms,
                          child: Text(
                            'Leer Aviso de Privacidad y Términos completos →',
                            style: TextStyle(
                              color: context.accentGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: state.isLoading ? null : _submit,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: state.isLoading
                          ? SizedBox(
                              key: const ValueKey('loading'),
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation(context.colors.onPrimary),
                              ),
                            )
                          : const Text('Crear Cuenta', key: ValueKey('label')),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('¿Ya tienes cuenta? ', style: context.textTheme.bodyMedium),
                  InkWell(
                    borderRadius: AppRadius.smR,
                    onTap: () => context.go(AppRoutes.login),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs / 2),
                      child: Text(
                        'Inicia sesión',
                        style: TextStyle(
                          color: context.accentGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _selectedTypeDescription {
    switch (_selectedType) {
      case UserType.yoer:
        return '✓ Ofrecerás servicios, usarás el Radar GPS y ganarás YoFans (puedes girar a Cliente cuando quieras).';
      case UserType.client:
        return '✓ Contratarás YOERs, publicarás tareas y seguirás perfiles como YoFan (puedes girar a YOER cuando quieras).';
      case null:
        return 'Selecciona tu modo principal para comenzar';
    }
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint,
    IconData icon, {
    TextInputType type = TextInputType.text,
    bool required = true,
    String? Function(String?)? validator,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: context.textTheme.labelLarge?.copyWith(letterSpacing: 1.0, fontSize: 12)),
      const SizedBox(height: AppSpacing.sm),
      TextFormField(
        controller: ctrl,
        keyboardType: type,
        style: context.textTheme.bodyLarge,
        decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, size: 18)),
        validator: validator ?? (v) {
          if (required && (v == null || v.isEmpty)) return 'Campo requerido';
          return null;
        },
      ),
    ]);
  }

  Widget _passwordField() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('CONTRASEÑA', style: context.textTheme.labelLarge?.copyWith(letterSpacing: 1.0, fontSize: 12)),
    const SizedBox(height: AppSpacing.sm),
    TextFormField(
      controller: _passwordCtrl,
      obscureText: _obscure,
      style: context.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: '••••••••',
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (v.length < 6) return 'Mínimo 6 caracteres';
        return null;
      },
    ),
  ]);

  Widget _confirmField() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('CONFIRMAR CONTRASEÑA', style: context.textTheme.labelLarge?.copyWith(letterSpacing: 1.0, fontSize: 12)),
    const SizedBox(height: AppSpacing.sm),
    TextFormField(
      controller: _confirmCtrl,
      obscureText: _obscureConfirm,
      style: context.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: '••••••••',
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (v != _passwordCtrl.text) return 'Las contraseñas no coinciden';
        return null;
      },
    ),
  ]);
}
