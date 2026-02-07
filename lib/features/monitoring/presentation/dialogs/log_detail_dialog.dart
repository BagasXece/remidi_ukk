import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/log_repository.dart';

class LogDetailDialog extends StatefulWidget {
  final String logId;

  const LogDetailDialog({
    Key? key,
    required this.logId,
  }) : super(key: key);

  @override
  _LogDetailDialogState createState() => _LogDetailDialogState();
}

class _LogDetailDialogState extends State<LogDetailDialog> {
  Map<String, dynamic>? _logDetail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLogDetail();
  }

  Future<void> _loadLogDetail() async {
    try {
      final repository = LogRepository();
      final detail = await repository.getLogDetail(widget.logId);
      
      setState(() {
        _logDetail = detail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.maxFinite,
        padding: const EdgeInsets.all(20),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text('Error: $_error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      );
    }

    final log = Map<String, dynamic>.from(_logDetail?['log'] ?? {});
    final diff = Map<String, dynamic>.from(_logDetail?['diff'] ?? {});
    final relatedData = _logDetail?['related_data'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.info, color: Colors.blue),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Detail Log Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const Divider(height: 24),

          // Basic Info
          _buildDetailSection(
            title: 'Informasi Dasar',
            children: [
              _buildDetailRow('ID Log', log['id']),
              _buildDetailRow('Waktu', log['detailed_time']),
              _buildDetailRow('User', log['user_display']),
              if (log['user_role'] != null)
                _buildDetailRow('Role', log['user_role']),
              _buildDetailRow('Tabel', log['table_name']),
              _buildDetailRow('Record ID', log['record_id']),
              _buildDetailRow('Operasi', log['operation']),
              if (log['ip_address'] != null)
                _buildDetailRow('IP Address', log['ip_address']),
              if (log['user_agent'] != null)
                _buildDetailRow('User Agent', log['user_agent']),
              if (log['application_name'] != null)
                _buildDetailRow('Aplikasi', log['application_name']),
            ],
          ),

          const Divider(height: 24),

          // Changes
          if (diff.isNotEmpty)
            _buildDetailSection(
              title: 'Perubahan Data',
              children: [
                ...diff.entries.map((entry) {
                  final key = entry.key;
                  final value = Map<String, dynamic>.from(entry.value);
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Lama',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      _formatValue(value['old']),
                                      style: const TextStyle(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Baru',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      _formatValue(value['new']),
                                      style: const TextStyle(
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),

          const Divider(height: 24),

          // Related Data
          if (relatedData != null)
            _buildDetailSection(
              title: 'Data Terkait',
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildRelatedData(relatedData),
                    ),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 24),

          // Close Button
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('TUTUP'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value ?? '-'),
          ),
        ],
      ),
    );
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'null';
    if (value is DateTime) {
      return DateFormat('dd/MM/yyyy HH:mm:ss').format(value);
    }
    if (value is Map || value is List) {
      return '${value.runtimeType}';
    }
    return value.toString();
  }

  List<Widget> _buildRelatedData(dynamic data) {
    if (data is Map) {
      return data.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.key}: ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Text(_formatValue(entry.value)),
              ),
            ],
          ),
        );
      }).toList();
    }
    
    return [
      Text(_formatValue(data)),
    ];
  }
}