import 'package:flutter/material.dart';

class KondisiAlatSelector extends StatelessWidget {
  final String selectedKondisi;
  final ValueChanged<String> onChanged;

  const KondisiAlatSelector({
    Key? key,
    required this.selectedKondisi,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Radio buttons
        Row(
          children: [
            _buildKondisiOption('baik', 'Baik', Colors.green, Icons.check_circle),
            const SizedBox(width: 8),
            _buildKondisiOption('rusak', 'Rusak', Colors.orange, Icons.build),
            const SizedBox(width: 8),
            _buildKondisiOption('hilang', 'Hilang', Colors.red, Icons.warning),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Description
        _buildKondisiDescription(selectedKondisi),
      ],
    );
  }

  Widget _buildKondisiOption(
    String value,
    String label,
    Color color,
    IconData icon,
  ) {
    final isSelected = selectedKondisi == value;
    
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Radio<String>(
                value: value,
                groupValue: selectedKondisi,
                onChanged: (v) => onChanged(v!),
                activeColor: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKondisiDescription(String kondisi) {
    String title;
    String description;
    Color color;

    switch (kondisi) {
      case 'rusak':
        title = 'Kondisi Rusak';
        description = 'Alat memiliki kerusakan fisik atau tidak berfungsi dengan baik. '
            'Denda 30% dari harga alat akan dikenakan.';
        color = Colors.orange;
        break;
      case 'hilang':
        title = 'Kondisi Hilang';
        description = 'Alat tidak dapat dikembalikan karena hilang. '
            'Denda 100% dari harga alat (ganti rugi) akan dikenakan.';
        color = Colors.red;
        break;
      default:
        title = 'Kondisi Baik';
        description = 'Alat dalam keadaan baik, berfungsi normal, '
            'tidak ada kerusakan signifikan. Tidak ada denda kondisi.';
        color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}