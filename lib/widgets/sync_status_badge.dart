import 'package:flutter/material.dart';
import '../models/student_model.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;
  final bool compact;

  const SyncStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    IconData icon;

    switch (status) {
      case SyncStatus.synced:
        bgColor = const Color(0xFFDCFCE7);
        fgColor = const Color(0xFF15803D);
        icon = Icons.cloud_done_rounded;
        break;
      case SyncStatus.syncing:
        bgColor = const Color(0xFFDBEAFE);
        fgColor = const Color(0xFF1D4ED8);
        icon = Icons.sync_rounded;
        break;
      case SyncStatus.pending:
        bgColor = const Color(0xFFFEF3C7);
        fgColor = const Color(0xFFB45309);
        icon = Icons.schedule_rounded;
        break;
      case SyncStatus.failed:
        bgColor = const Color(0xFFFEE2E2);
        fgColor = const Color(0xFFB91C1C);
        icon = Icons.cloud_off_rounded;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fgColor.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == SyncStatus.syncing)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(fgColor),
              ),
            )
          else
            Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
