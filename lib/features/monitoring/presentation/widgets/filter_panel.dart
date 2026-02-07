import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/log_bloc.dart';
import '../../bloc/log_event.dart';
import '../../bloc/log_state.dart';

class FilterPanel extends StatefulWidget {
  final LogState state;

  const FilterPanel({
    Key? key,
    required this.state,
  }) : super(key: key);

  @override
  _FilterPanelState createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  String? _selectedTable;
  String? _selectedOperation;
  String? _selectedUserRole;

  @override
  void initState() {
    super.initState();
    _selectedTable = widget.state.filter.tableName;
    _selectedOperation = widget.state.filter.operation;
    _selectedUserRole = widget.state.filter.userRole;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final state = widget.state;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Filter Log Activity',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // Table Filter
          if (state.availableTables.isNotEmpty)
            _buildDropdownFilter(
              label: 'Tabel',
              value: _selectedTable,
              items: ['Semua', ...state.availableTables],
              onChanged: (value) {
                setState(() => _selectedTable = value == 'Semua' ? null : value);
                _applyFilters(bloc, state);
              },
            ),

          const SizedBox(height: 12),

          // Operation Filter
          if (state.availableOperations.isNotEmpty)
            _buildDropdownFilter(
              label: 'Operasi',
              value: _selectedOperation,
              items: ['Semua', ...state.availableOperations],
              onChanged: (value) {
                setState(() => _selectedOperation = value == 'Semua' ? null : value);
                _applyFilters(bloc, state);
              },
            ),

          const SizedBox(height: 12),

          // User Role Filter
          if (state.availableUserRoles.isNotEmpty)
            _buildDropdownFilter(
              label: 'Role User',
              value: _selectedUserRole,
              items: ['Semua', ...state.availableUserRoles],
              onChanged: (value) {
                setState(() => _selectedUserRole = value == 'Semua' ? null : value);
                _applyFilters(bloc, state);
              },
            ),

          const SizedBox(height: 16),

          // Filter Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedTable = null;
                      _selectedOperation = null;
                      _selectedUserRole = null;
                    });
                    _applyFilters(bloc, state, reset: true);
                  },
                  child: const Text('Reset Filter'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _applyFilters(bloc, state),
                  child: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item == 'Semua' ? null : item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          isExpanded: true,
        ),
      ],
    );
  }

  void _applyFilters(LogBloc bloc, LogState state, {bool reset = false}) {
    final newFilter = state.filter.copyWith(
      tableName: reset ? null : _selectedTable,
      operation: reset ? null : _selectedOperation,
      userRole: reset ? null : _selectedUserRole,
      page: 1,
    );

    bloc.add(ApplyFilterEvent(filter: newFilter));
  }
}