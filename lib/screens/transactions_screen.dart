import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/screens/add_transaction_screen.dart';
import 'package:cc_tracker/screens/edit_transaction_screen.dart';
import 'package:cc_tracker/widgets/empty_state.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Transaction> _allTransactions = [];
  List<Transaction> _filteredTransactions = [];
  
  TransactionFilter _selectedFilter = TransactionFilter.all;
  TransactionSort _selectedSort = TransactionSort.newestFirst;
  
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadTransactions() {
    setState(() {
      _allTransactions = DatabaseService.getAllTransactions();
      _applyFiltersAndSort();
    });
  }

  void _applyFiltersAndSort() {
    List<Transaction> filtered = List.from(_allTransactions);

    // Apply filter
    switch (_selectedFilter) {
      case TransactionFilter.posted:
        filtered = filtered.where((t) => t.status == TransactionStatus.posted).toList();
        break;
      case TransactionFilter.unposted:
        filtered = filtered.where((t) => t.status == TransactionStatus.unposted).toList();
        break;
      case TransactionFilter.paid:
        filtered = filtered.where((t) => t.isPaid).toList();
        break;
      case TransactionFilter.unpaid:
        filtered = filtered.where((t) => !t.isPaid).toList();
        break;
      case TransactionFilter.all:
        break;
    }

    // Apply search
    if (_searchController.text.isNotEmpty) {
      final searchQuery = _searchController.text.toLowerCase();
      filtered = filtered.where((t) {
        return t.merchant.toLowerCase().contains(searchQuery) ||
               t.amount.toString().contains(searchQuery);
      }).toList();
    }

    // Apply sort
    switch (_selectedSort) {
      case TransactionSort.newestFirst:
        filtered.sort((a, b) => b.date.compareTo(a.date));
        break;
      case TransactionSort.oldestFirst:
        filtered.sort((a, b) => a.date.compareTo(b.date));
        break;
      case TransactionSort.highestAmount:
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case TransactionSort.lowestAmount:
        filtered.sort((a, b) => a.amount.compareTo(b.amount));
        break;
    }

    setState(() {
      _filteredTransactions = filtered;
    });
  }

  Future<void> _editTransaction(Transaction transaction) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTransactionScreen(transaction: transaction),
      ),
    );

    if (result != null && result is Transaction) {
      await DatabaseService.updateTransaction(result);
      _loadTransactions();
    }
  }

  void _showFilterMenu() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusLarge),
        ),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter By',
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Wrap(
              spacing: AppConstants.paddingSmall,
              children: TransactionFilter.values.map((filter) {
                return FilterChip(
                  label: Text(_getFilterLabel(filter)),
                  selected: _selectedFilter == filter,
                  onSelected: (selected) {
                    setState(() {
                      _selectedFilter = filter;
                      _applyFiltersAndSort();
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              'Sort By',
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),
            ...TransactionSort.values.map((sort) {
              return RadioListTile<TransactionSort>(
                title: Text(_getSortLabel(sort)),
                value: sort,
                groupValue: _selectedSort,
                onChanged: (value) {
                  setState(() {
                    _selectedSort = value!;
                    _applyFiltersAndSort();
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  String _getFilterLabel(TransactionFilter filter) {
    switch (filter) {
      case TransactionFilter.all:
        return AppStrings.all;
      case TransactionFilter.posted:
        return AppStrings.posted;
      case TransactionFilter.unposted:
        return AppStrings.unposted;
      case TransactionFilter.paid:
        return AppStrings.paid;
      case TransactionFilter.unpaid:
        return AppStrings.unpaid;
    }
  }

  String _getSortLabel(TransactionSort sort) {
    switch (sort) {
      case TransactionSort.newestFirst:
        return AppStrings.newestFirst;
      case TransactionSort.oldestFirst:
        return AppStrings.oldestFirst;
      case TransactionSort.highestAmount:
        return AppStrings.highestAmount;
      case TransactionSort.lowestAmount:
        return AppStrings.lowestAmount;
    }
  }

  Map<String, List<Transaction>> _groupTransactionsByMonth() {
    final Map<String, List<Transaction>> grouped = {};
    
    for (var transaction in _filteredTransactions) {
      final monthYear = DateFormat('MMMM yyyy').format(transaction.date);
      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(transaction);
    }
    
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final groupedTransactions = _groupTransactionsByMonth();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: AppStrings.searchTransactions,
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) => _applyFiltersAndSort(),
              )
            : Row(
                children: [
                  Text(AppEmojis.list),
                  SizedBox(width: AppConstants.paddingSmall),
                  Text(AppStrings.allTransactions),
                ],
              ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                  _applyFiltersAndSort();
                });
              },
            )
          else ...[
            IconButton(
              icon: Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
            IconButton(
              icon: Icon(Icons.filter_list),
              onPressed: _showFilterMenu,
            ),
          ],
        ],
      ),
      body: _allTransactions.isEmpty
          ? _buildEmptyState()
          : _filteredTransactions.isEmpty
              ? _buildNoResultsState()
              : _buildTransactionsList(groupedTransactions),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
          if (result == true) {
            _loadTransactions();
          }
        },
        backgroundColor: AppConstants.primaryColor,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.receipt_long,
      title: AppStrings.noTransactions,
      message: AppStrings.addFirstTransaction,
      actionLabel: 'Add Transaction',
      onAction: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddTransactionScreen(),
          ),
        );
        if (result == true) {
          _loadTransactions();
        }
      },
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              'No matching transactions',
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondary,
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Text(
              'Try adjusting your filters or search query',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppConstants.fontSizeMedium,
                color: AppConstants.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsList(Map<String, List<Transaction>> groupedTransactions) {
    return ListView(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      children: [
        // Active filters display
        if (_selectedFilter != TransactionFilter.all || _searchController.text.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: AppConstants.paddingMedium),
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing: ${_getFilterLabel(_selectedFilter)} • ${_getSortLabel(_selectedSort)}',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedFilter = TransactionFilter.all;
                      _selectedSort = TransactionSort.newestFirst;
                      _searchController.clear();
                      _applyFiltersAndSort();
                    });
                  },
                  child: Text('Clear'),
                ),
              ],
            ),
          ),

        // Grouped transactions
        ...groupedTransactions.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                child: Text(
                  '─── ${entry.key} ───',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ),
              ...entry.value.map((transaction) {
                return _buildTransactionCard(transaction);
              }).toList(),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
        decoration: BoxDecoration(
          color: AppConstants.errorColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: AppConstants.paddingLarge),
        child: Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppConstants.unpostedColor),
                SizedBox(width: AppConstants.paddingSmall),
                Expanded(child: Text(AppStrings.deleteTransaction)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.deleteConfirm),
                SizedBox(height: AppConstants.paddingMedium),
                Container(
                  padding: EdgeInsets.all(AppConstants.paddingSmall),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: AppConstants.errorColor),
                      SizedBox(width: AppConstants.paddingSmall),
                      Expanded(
                        child: Text(
                          'This action cannot be undone',
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeSmall,
                            color: AppConstants.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorColor,
                  foregroundColor: Colors.white,
                ),
                child: Text(AppStrings.delete),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        await DatabaseService.deleteTransaction(transaction.id);
        _loadTransactions();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ Transaction deleted'),
              backgroundColor: AppConstants.postedColor,
            ),
          );
        }
      },
      child: Card(
        margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        child: InkWell(
          onTap: () => _editTransaction(transaction),
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          child: Padding(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            child: Row(
              children: [
                // Status Indicator
                Container(
                  width: 4,
                  height: 50,
                  decoration: BoxDecoration(
                    color: transaction.isPaid
                        ? AppConstants.paidColor
                        : transaction.status == TransactionStatus.posted
                            ? AppConstants.postedColor
                            : AppConstants.unpostedColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: AppConstants.paddingMedium),
                
                // Transaction Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${DateFormat(AppConstants.dateFormatShort).format(transaction.date)} • ',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeSmall,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              transaction.merchant,
                              style: TextStyle(
                                fontSize: AppConstants.fontSizeMedium,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppConstants.paddingSmall),
                      Row(
                        children: [
                          Text(
                            '${AppConstants.currencySymbol}${transaction.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeLarge,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: AppConstants.paddingSmall),
                          Text('•'),
                          SizedBox(width: AppConstants.paddingSmall),
                          _buildStatusChip(transaction),
                          if (transaction.isPaid) ...[
                            SizedBox(width: AppConstants.paddingSmall),
                            Text('•'),
                            SizedBox(width: AppConstants.paddingSmall),
                            Icon(Icons.check_circle, size: 16, color: AppConstants.paidColor),
                            Text(
                              ' ${AppStrings.paid}',
                              style: TextStyle(
                                fontSize: AppConstants.fontSizeSmall,
                                color: AppConstants.paidColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (transaction.isInstallment) ...[
                            SizedBox(width: AppConstants.paddingSmall),
                            Text('🔄'),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Edit Icon
                Icon(
                  Icons.chevron_right,
                  color: AppConstants.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(Transaction transaction) {
    final color = transaction.status == TransactionStatus.posted
        ? AppConstants.postedColor
        : AppConstants.unpostedColor;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Text(
        transaction.status.displayName,
        style: TextStyle(
          fontSize: AppConstants.fontSizeSmall,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

enum TransactionFilter {
  all,
  posted,
  unposted,
  paid,
  unpaid,
}

enum TransactionSort {
  newestFirst,
  oldestFirst,
  highestAmount,
  lowestAmount,
}