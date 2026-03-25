import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_library_app/providers/borrowing_provider.dart';
import 'package:flutter_library_app/widgets/common/loading_widget.dart';
import 'package:flutter_library_app/widgets/common/error_widget.dart';
import 'package:flutter_library_app/widgets/common/empty_widget.dart';
import 'package:flutter_library_app/widgets/borrowing/borrowing_status_badge_widget.dart';
import 'package:flutter_library_app/models/borrowing_record.dart';

class BorrowingListPage extends StatefulWidget {
  const BorrowingListPage({Key? key}) : super(key: key);

  @override
  State<BorrowingListPage> createState() => _BorrowingListPageState();
}

class _BorrowingListPageState extends State<BorrowingListPage> {
  String? _selectedStatus;
  final List<String> _statusOptions = ['all', 'pending', 'normal', 'overdue'];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    final provider = context.read<BorrowingProvider>();
    provider.getRecords(
      status: _selectedStatus == 'all' ? null : _selectedStatus,
      refresh: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('借阅管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // 导航到新增借阅页面
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 筛选栏
          Container(
            padding: const EdgeInsets.all(8),
            child: DropdownButton<String>(
              value: _selectedStatus ?? 'all',
              items: _statusOptions.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_getStatusLabel(status)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value == 'all' ? null : value;
                });
                _loadRecords();
              },
            ),
          ),
          // 借阅记录列表
          Expanded(
            child: Consumer<BorrowingProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.records.isEmpty) {
                  return const LoadingWidget(message: '加载中...');
                }

                if (provider.error != null && provider.records.isEmpty) {
                  return ErrorDisplayWidget(
                    error: provider.error!,
                    onRetry: _loadRecords,
                  );
                }

                if (provider.records.isEmpty) {
                  return EmptyWidget(
                    message: '暂无借阅记录',
                    onRefresh: _loadRecords,
                  );
                }

                return ListView.builder(
                  itemCount: provider.records.length,
                  itemBuilder: (context, index) {
                    final record = provider.records[index];
                    return _buildRecordItem(record);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordItem(BorrowingRecord record) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text('用户 ID: ${record.userId}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('书籍 ID: ${record.bookId}'),
            const SizedBox(height: 4),
            Text('借阅时间: ${_formatDate(record.borrowedAt)}'),
            Text('截止时间: ${_formatDate(record.dueDate)}'),
          ],
        ),
        trailing: BorrowingStatusBadgeWidget(
          status: record.status,
          overdueDays: record.overdueDays,
          isMember: false, // 需要从用户信息获取
        ),
        onTap: () {
          // 导航到借阅详情页面
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'all':
        return '全部';
      case 'pending':
        return '待审核';
      case 'normal':
        return '正常';
      case 'overdue':
        return '逾期';
      default:
        return status;
    }
  }
}