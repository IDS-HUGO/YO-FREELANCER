// ============================================================================
// YO-FREELANCER — CALIFICACIÓN DE TRABAJOS (CLIENTE <-> YOER)
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../viewmodels/social_viewmodel.dart';

class RateWorkSheet extends ConsumerStatefulWidget {
  final String reviewedUserId;
  final String reviewedUserName;
  final String workTitle;
  final String? serviceId;
  final String? bookingId;
  final String? taskRequestId;

  const RateWorkSheet({
    super.key,
    required this.reviewedUserId,
    required this.reviewedUserName,
    required this.workTitle,
    this.serviceId,
    this.bookingId,
    this.taskRequestId,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String reviewedUserId,
    required String reviewedUserName,
    required String workTitle,
    String? serviceId,
    String? bookingId,
    String? taskRequestId,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => RateWorkSheet(
        reviewedUserId: reviewedUserId,
        reviewedUserName: reviewedUserName,
        workTitle: workTitle,
        serviceId: serviceId,
        bookingId: bookingId,
        taskRequestId: taskRequestId,
      ),
    );
  }

  @override
  ConsumerState<RateWorkSheet> createState() => _RateWorkSheetState();
}

class _RateWorkSheetState extends ConsumerState<RateWorkSheet> {
  int _rating = 5;
  final Set<String> _selectedTags = {};
  final _commentCtrl = TextEditingController();
  bool _submitting = false;

  static const _quickTags = [
    'Puntual',
    'Trabajo impecable',
    'Excelente trato',
    'Comunicación clara',
    'Precio justo',
    '100% Recomendado',
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    switch (_rating) {
      case 5:
        return '¡Excelente trabajo! (5/5)';
      case 4:
        return 'Muy buen trabajo (4/5)';
      case 3:
        return 'Cumplió lo acordado (3/5)';
      case 2:
        return 'Puede mejorar (2/5)';
      default:
        return 'Mala experiencia (1/5)';
    }
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    if (user.id == widget.reviewedUserId) {
      showAppSnackBar(context, 'No puedes calificar tu propio trabajo.', isError: true);
      return;
    }

    final accepted = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.socialPost,
      customTitle: 'Privacidad en Calificaciones Públicas',
    );
    if (!accepted || !mounted) return;

    setState(() => _submitting = true);
    try {
      final tagsPrefix = _selectedTags.isNotEmpty
          ? '[${_selectedTags.join(' · ')}] '
          : '';
      final fullComment = '$tagsPrefix${_commentCtrl.text.trim()}'.trim();

      await ref.read(socialDataSourceProvider).submitWorkReview(
            reviewerId: user.id,
            reviewerName: user.fullName,
            reviewerImageUrl: user.profileImageUrl,
            reviewerRole: user.isYoer ? 'YOER' : 'CLIENT',
            reviewedId: widget.reviewedUserId,
            serviceId: widget.serviceId,
            bookingId: widget.bookingId,
            taskRequestId: widget.taskRequestId,
            rating: _rating,
            comment: fullComment.isEmpty ? _ratingLabel : fullComment,
          );

      ref.invalidate(userReviewsProvider(widget.reviewedUserId));

      if (!mounted) return;
      Navigator.of(context).pop(true);
      showAppSnackBar(context, '¡Gracias! Tu calificación fue registrada.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppErrorDialog(
        context,
        title: 'No se pudo enviar la calificación',
        message: e.toString().replaceAll('Exception: ', ''),
      );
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Calificar trabajo', style: context.textTheme.titleLarge),
                        Text(
                          '${widget.workTitle} · ${widget.reviewedUserName}',
                          style: context.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Estrellas grandes e interactivas
              Center(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        final selected = star <= _rating;
                        return IconButton(
                          onPressed: () => setState(() => _rating = star),
                          iconSize: 42,
                          icon: Icon(
                            selected ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: selected ? const Color(0xFFFFB300) : context.textHint,
                          ),
                        );
                      }),
                    ),
                    Text(
                      _ratingLabel,
                      style: TextStyle(
                        color: context.accentGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                '¿Qué destacas?',
                style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickTags.map((tag) {
                  final sel = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: sel,
                    showCheckmark: false,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              TextField(
                controller: _commentCtrl,
                maxLines: 3,
                style: TextStyle(color: context.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Reseña del trabajo (opcional)',
                  hintText: 'Comparte cómo fue tu experiencia...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.star_rounded, size: 20),
                  label: Text(_submitting ? 'Enviando...' : 'Publicar Calificación'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
