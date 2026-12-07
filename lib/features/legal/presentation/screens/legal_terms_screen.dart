// lib/features/legal/presentation/screens/legal_terms_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/privacy_notices.dart';
import '../widgets/privacy_consent_sheet.dart';

class LegalTermsScreen extends StatefulWidget {
  final bool requireAcceptance;
  final VoidCallback? onAccepted;
  final int initialTabIndex;

  const LegalTermsScreen({
    super.key,
    this.requireAcceptance = false,
    this.onAccepted,
    this.initialTabIndex = 0,
  });

  @override
  State<LegalTermsScreen> createState() => _LegalTermsScreenState();
}

class _LegalTermsScreenState extends State<LegalTermsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Privacidad y Términos Legales'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: context.accentGreen,
          labelColor: context.accentGreen,
          unselectedLabelColor: context.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
          tabs: const [
            Tab(text: 'Aviso Privacidad'),
            Tab(text: 'Reglas de Uso'),
            Tab(text: 'Pagos & Escrow'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: context.accentGreenBg,
                border: Border(bottom: BorderSide(color: context.accentGreen.withValues(alpha: 0.3))),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_user_rounded, color: context.accentGreen, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Cumplimiento estricto LFPDPPP, Código de Comercio y LFPC en los Estados Unidos Mexicanos · Versión ${PrivacyNotices.version}',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  _PrivacyTab(),
                  _TermsOfUseTab(),
                  _PaymentAndCommissionTab(),
                ],
              ),
            ),

            if (widget.requireAcceptance)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.surface,
                  border: Border(top: BorderSide(color: context.border, width: 1.0)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CheckboxListTile(
                      value: _accepted,
                      onChanged: (v) => setState(() => _accepted = v ?? false),
                      title: Text(
                        'He leído, comprendo y acepto el Aviso de Privacidad Integral (LFPDPPP), los Términos de Uso y la Política de Intermediación (10%).',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: context.accentGreen,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _accepted
                            ? () async {
                                await PrivacyConsentHelper.recordAcceptance(PrivacyScope.general);
                                await PrivacyConsentHelper.recordAcceptance(PrivacyScope.serviceContract);
                                widget.onAccepted?.call();
                                if (context.mounted) context.pop(true);
                              }
                            : null,
                        child: const Text('Aceptar Aviso de Privacidad y Continuar'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyTab extends StatelessWidget {
  const _PrivacyTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        for (final clause in PrivacyNotices.integralClauses)
          _clauseCard(
            context,
            number: clause.number,
            title: clause.title,
            content: clause.body,
          ),
      ],
    );
  }
}

class _TermsOfUseTab extends StatelessWidget {
  const _TermsOfUseTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        _clauseCard(
          context,
          number: '1',
          title: 'Naturaleza del Servicio y Cuenta Dual (Cliente / YOER)',
          content:
              'YO FREELANCER es una plataforma tecnológica y red social profesional que conecta clientes con '
              'prestadores independientes ("YOERs"). Todo usuario verificado puede alternar libremente entre el '
              'modo Cliente y el modo YOER desde su perfil.',
        ),
        _clauseCard(
          context,
          number: '2',
          title: 'Prohibición de Autocontratación y Auto-Postulación',
          content:
              'Aunque un mismo usuario puede operar como Cliente y como YOER, queda estrictamente prohibido y '
              'bloqueado por sistema postularse, asignarse o ejecutar tareas publicadas por uno mismo, así como '
              'reservar o autocalificar servicios propios.',
        ),
        _clauseCard(
          context,
          number: '3',
          title: 'Reglas de Agenda, Fechas Futuras y Radar Municipal',
          content:
              'Toda tarea agendada o reserva debe programarse en fechas y horarios estrictamente posteriores al '
              'momento actual. El Radar GPS delimita las tareas presenciales al radio en kilómetros seleccionado '
              'por el usuario dentro de su zona o municipio para garantizar puntualidad y viabilidad real.',
        ),
        _clauseCard(
          context,
          number: '4',
          title: 'Comunidad Social ("YoFans"), Publicaciones y Calificaciones',
          content:
              'Los Clientes pueden seguir a YOERs y los YOERs a Clientes ("Ser YoFan"), compartir publicaciones '
              'de trabajos reales y calificar de 1 a 5 estrellas los servicios concluidos. Queda prohibido publicar '
              'contenido ofensivo, engañoso, ilegal o datos privados de terceros.',
        ),
        _clauseCard(
          context,
          number: '5',
          title: 'Publicidad Transparente ("Yoer Ads")',
          content:
              'Conforme a los lineamientos de PROFECO, todo servicio promocionado mediante campañas de alcance '
              'mostrará siempre la insignia visible "Patrocinado".',
        ),
      ],
    );
  }
}

class _PaymentAndCommissionTab extends StatelessWidget {
  const _PaymentAndCommissionTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        _clauseCard(
          context,
          number: '6',
          title: 'Sistema de Pago en Garantía (Escrow)',
          content:
              'Cuando un cliente realiza el pago de un servicio, el importe queda resguardado en garantía '
              '(Escrow) y no se transfiere al YOER sino hasta que el servicio es completado satisfactoriamente.',
        ),
        _clauseCard(
          context,
          number: '7',
          title: 'Comisión de Intermediación de la Plataforma (10%)',
          content:
              'YO FREELANCER retiene únicamente el 10% (diez por ciento) sobre el monto liquidado por concepto '
              'de uso tecnológico, validación biométrica, pasarela bancaria y soporte. El 90% íntegro se abona '
              'a la billetera YOER Cash del prestador.',
        ),
        _clauseCard(
          context,
          number: '8',
          title: 'Política de Cancelaciones y Reembolsos',
          content:
              '• Cancelación del cliente con +24 horas de anticipación: Reembolso del 100%.\n'
              '• Cancelación del cliente con menos de 24 horas: Cargo compensatorio del 20%.\n'
              '• Incumplimiento o cancelación del YOER: Reembolso del 100% al cliente, envío automático de '
              'reemplazo urgente al Radar y registro de amonestación.',
        ),
      ],
    );
  }
}

Widget _clauseCard(
  BuildContext context, {
  required String number,
  required String title,
  required String content,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 28),
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.accentGreenBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.accentGreen.withValues(alpha: 0.4)),
                ),
                child: Text(
                  number,
                  style: TextStyle(
                    color: context.accentGreen,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(
            content,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}
