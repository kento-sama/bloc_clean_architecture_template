import 'package:material_ui/material_ui.dart';

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.pageSize,
    required this.onPageChanged,
    required this.onPageSizeChanged,
  });

  final int currentPage;
  final int lastPage;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;

  @override
  Widget build(BuildContext context) {
    final normalizedLastPage = lastPage < 1 ? 1 : lastPage;
    final normalizedCurrentPage = currentPage.clamp(1, normalizedLastPage);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Rows per page'),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: pageSize,
                items: const [10, 20, 50, 100]
                    .map(
                      (value) => DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) onPageSizeChanged(value);
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Previous page',
                onPressed: normalizedCurrentPage > 1
                    ? () => onPageChanged(normalizedCurrentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const Text('Page'),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: normalizedCurrentPage,
                underline: const SizedBox.shrink(),
                items: List.generate(normalizedLastPage, (index) {
                  final value = index + 1;
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value'),
                  );
                }),
                onChanged: (value) {
                  if (value != null) onPageChanged(value);
                },
              ),
              Text('of $normalizedLastPage'),
              IconButton(
                tooltip: 'Next page',
                onPressed: normalizedCurrentPage < normalizedLastPage
                    ? () => onPageChanged(normalizedCurrentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
