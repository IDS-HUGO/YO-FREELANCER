import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import 'kyc_id_capture_screen.dart';

/// Primer paso del flujo de verificación facial (Tarea 2, ver docs/KYC.md).
class KycConsentScreen extends StatefulWidget {
  const KycConsentScreen({super.key});

  @override
  State<KycConsentScreen> createState() => _KycConsentScreenState();
}

class _KycConsentScreenState extends State<KycConsentScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: context.accentGreenBg,
                  borderRadius: AppRadius.xlR,
                ),
                child: Icon(Icons.verified_user_rounded, size: 36, color: context.accentGreen),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Verifica tu identidad (KYC)', style: context.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.surface,
                      borderRadius: AppRadius.lgR,
                      border: Border.all(color: context.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Antes de continuar necesitamos verificar tu identidad para '
                          'proteger a Clientes y YOERs en la comunidad de YO FREE-LANCER. Te pediremos:\n\n'
                          '1. Una foto de tu identificación oficial (INE o pasaporte).\n'
                          '2. Una selfie tuya en tiempo real.\n\n'
                          'GARANTÍA LFPDPPP DE CERO ALMACENAMIENTO:\n'
                          'Estas imágenes se procesan automáticamente en memoria RAM efímera para comparar '
                          'tu rostro con tu identificación y SE ELIMINAN DE INMEDIATO. Jamás se guardan en disco '
                          'ni en bases de datos; únicamente conservamos el estado verificado/no verificado.',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.textPrimary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextButton.icon(
                          onPressed: () => context.push(AppRoutes.legalTerms),
                          icon: const Icon(Icons.privacy_tip_outlined, size: 16),
                          label: const Text('Consultar Aviso de Privacidad Integral'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              CheckboxListTile(
                value: _accepted,
                onChanged: (v) => setState(() => _accepted = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: context.accentGreen,
                title: Text(
                  'He leído el Aviso de Privacidad Biométrico y autorizo la comparación facial efímera sin retención de imágenes.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _accepted
                      ? () async {
                          await PrivacyConsentHelper.recordAcceptance(PrivacyScope.biometricKyc);
                          if (!context.mounted) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const KycIdCaptureScreen(),
                            ),
                          );
                        }
                      : null,
                  child: const Text('Aceptar y Verificar Identidad'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
