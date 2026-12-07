// ============================================================================
// YO-FREELANCER — RECUADRO ENMARCADO DE FECHA, HORA Y GEOLOCALIZACIÓN
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../data/datasources/task_remote_datasource.dart';

/// Recuadro de alta visibilidad solar que enmarca claramente la fecha, la hora,
/// las horas estimadas y la ubicación GPS de cada tarea.
class TaskScheduleFrame extends StatelessWidget {
  final TaskRequestEntity task;
  final bool compact;

  const TaskScheduleFrame({
    super.key,
    required this.task,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = task.mode == TaskMode.expres && task.primaryScheduledDateTime == null;
    final frameColor = isUrgent ? context.accentOrange : context.accentGreen;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? AppSpacing.sm + 4 : AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: isUrgent
            ? frameColor.withValues(alpha: 0.10)
            : context.accentGreenBg,
        borderRadius: AppRadius.mdR,
        border: Border.all(
          color: frameColor.withValues(alpha: 0.55),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Fecha enmarcada
              _pillItem(
                context,
                icon: Icons.calendar_month_rounded,
                label: 'FECHA',
                value: task.formattedDateText,
                accent: frameColor,
              ),
              // Hora enmarcada
              _pillItem(
                context,
                icon: Icons.access_time_filled_rounded,
                label: 'HORA',
                value: task.formattedTimeText,
                accent: frameColor,
              ),
              if (task.estimatedHours != null && task.estimatedHours! > 0)
                _pillItem(
                  context,
                  icon: Icons.timelapse_rounded,
                  label: 'DURACIÓN',
                  value: '${task.estimatedHours!.toStringAsFixed(task.estimatedHours! % 1 == 0 ? 0 : 1)} h',
                  accent: frameColor,
                ),
            ],
          ),
          if (task.address != null || task.hasCoordinates || task.distanceKm != null) ...[
            const SizedBox(height: 8),
            Divider(height: 1, color: frameColor.withValues(alpha: 0.25)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  task.serviceMode == TaskServiceMode.enLinea
                      ? Icons.laptop_mac_rounded
                      : Icons.location_on_rounded,
                  size: 16,
                  color: frameColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    task.serviceMode == TaskServiceMode.enLinea
                        ? 'Modalidad 100% en línea / remota'
                        : (task.address?.isNotEmpty == true
                            ? task.address!
                            : 'GPS registrado (${task.latitude!.toStringAsFixed(4)}, ${task.longitude!.toStringAsFixed(4)})'),
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (task.distanceKm != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: context.surface,
                      borderRadius: AppRadius.pillR,
                      border: Border.all(color: frameColor.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      GeoUtils.formatDistance(task.distanceKm!),
                      style: TextStyle(
                        color: frameColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _pillItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: AppRadius.smR,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: accent,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
