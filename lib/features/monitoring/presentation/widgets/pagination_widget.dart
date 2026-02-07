import 'package:flutter/material.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final bool hasMore;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const PaginationWidget({
    Key? key,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.hasMore,
    this.onPrevious,
    this.onNext,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halaman $currentPage dari $totalPages',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Total: $totalCount log',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),

          // Navigation Buttons
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: onPrevious,
                tooltip: 'Halaman Sebelumnya',
                disabledColor: Colors.grey,
              ),
              Text('$currentPage'),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: onNext,
                tooltip: 'Halaman Berikutnya',
                disabledColor: Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}