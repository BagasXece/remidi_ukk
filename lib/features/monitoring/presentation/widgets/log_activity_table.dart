import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/log_activity_model.dart';

class LogActivityTable extends StatelessWidget {
  final List<LogActivity> logs;
  final ValueChanged<String> onViewDetail;
  final ScrollController? scrollController;

  const LogActivityTable({
    Key? key,
    required this.logs,
    required this.onViewDetail,
    this.scrollController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('HH:mm');
    final dateFormatFull = DateFormat('dd/MM/yyyy');

    return ListView.builder(
      controller: scrollController,
      padding: EdgeInsets.zero,
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        final isSystem = log.userRole == 'system';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Operation Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: log.operationColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Center(
                    child: Text(
                      log.operationIcon,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Time and User Info
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateFormat.format(log.eventTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        dateFormatFull.format(log.eventTime),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        log.userDisplayName,
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (log.userRole != null && !isSystem)
                        Text(
                          log.userRole!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      if (isSystem)
                        const Text(
                          'Sistem',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.deepPurple,
                          ),
                        ),
                    ],
                  ),
                ),

                // Action and Table Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.operationText,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: log.operationColor,
                        ),
                      ),
                      Text(
                        log.tableDisplayName,
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (log.changedColumns != null &&
                          log.changedColumns!.isNotEmpty)
                        Text(
                          '${log.changedColumns!.length} kolom',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                    ],
                  ),
                ),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (log.ipAddress != null)
                        Text(
                          log.ipAddress!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (log.applicationName != null)
                        Text(
                          log.applicationName!,
                          style: const TextStyle(fontSize: 11),
                        ),
                      if (log.summary != null)
                        Text(
                          log.summary!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.blue,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),

                // Action Button
                IconButton(
                  icon: const Icon(Icons.visibility, size: 20),
                  onPressed: () => onViewDetail(log.id),
                  tooltip: 'View Details',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}