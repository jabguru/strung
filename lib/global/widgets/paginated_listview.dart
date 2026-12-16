import 'package:strung/core/data/models/paginated_response.dart';
import 'package:strung/global/widgets/app_refresher.dart';
import 'package:strung/global/widgets/loading/loading_indicator.dart';
import 'package:flutter/material.dart';

/// A reusable paginated ListView that handles loading more data when the
/// user scrolls to the end of the list. Manages: automatic pagination,
/// accumulating previous data with new data, loading indicators for initial
/// and pagination states, empty state handling, custom item separators.
///
/// Usage:
/// ```dart
/// PaginatedListView<TransactionModel>(
///   paginatedData: state is GetTransactionsSuccess ? state.transactions : null,
///   itemBuilder: (context, transaction, index) => TransactionItem(transaction),
///   onLoadMore: () => context.read<WalletCubit>().getTransactions(
///     page: state.transactions.nextPage,
///   ),
///   isLoading: state is GetTransactionsLoading,
///   separatorBuilder: (context, index) => const Divider(),
///   emptyWidget: const Text('No transactions found'),
/// )
/// ```
class PaginatedListView<T> extends StatefulWidget {
  const PaginatedListView({
    super.key,
    required this.paginatedData,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.isLoading,
    this.onRefresh,
    this.separatorBuilder,
    this.loadingIndicator,
    this.paginationLoadingIndicator,
    this.emptyWidget,
    this.padding,
    this.physics = const BouncingScrollPhysics(),
    this.shrinkWrap = false,
    this.scrollController,
    this.loadMoreThreshold = 0.8,
    this.scrollDirection = Axis.vertical,
  });

  final PaginatedResponseModel<T>? paginatedData;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final bool isLoading;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final Widget? loadingIndicator;
  final Widget? paginationLoadingIndicator;
  final Widget? emptyWidget;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final ScrollController? scrollController;

  /// Threshold (0.0 to 1.0) of scroll position to trigger load more.
  final double loadMoreThreshold;
  final VoidCallback? onRefresh;
  final Axis scrollDirection;

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  late ScrollController _scrollController;
  bool _isLoadingMore = false;
  List<T> _allItems = [];

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.paginatedData != null && mounted) {
      setState(() {
        final currentPage = widget.paginatedData!.pageNumber;
        final newData = widget.paginatedData!.data;
        _allItems = currentPage == 0 ? List<T>.from(newData) : (_allItems..addAll(newData));
      });
    }
  }

  @override
  void didUpdateWidget(PaginatedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paginatedData == null) return;

    final currentPage = widget.paginatedData!.pageNumber;
    final newData = widget.paginatedData!.data;

    setState(() {
      if (currentPage == 0) {
        _allItems = List<T>.from(newData);
        _isLoadingMore = false;
      } else {
        final existingItemsCount = _allItems.length;
        final expectedItemsCount = currentPage * widget.paginatedData!.pageSize;
        if (existingItemsCount < expectedItemsCount + newData.length) {
          final itemsToAdd = newData.where((item) => !_allItems.contains(item)).toList();
          _allItems.addAll(itemsToAdd);
        }
        _isLoadingMore = false;
      }
    });
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final threshold = maxScroll * widget.loadMoreThreshold;

    if (currentScroll >= threshold &&
        !_isLoadingMore &&
        !widget.isLoading &&
        widget.paginatedData != null &&
        !widget.paginatedData!.last) {
      setState(() => _isLoadingMore = true);
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.paginatedData == null && widget.isLoading) {
      return Center(child: widget.loadingIndicator ?? const LoadingIndicator(size: 28.0));
    }

    if (_allItems.isEmpty && widget.paginatedData != null) {
      return widget.emptyWidget ?? const SizedBox.shrink();
    }

    final listView = widget.separatorBuilder != null ? _buildSeparatedList() : _buildNormalList();

    return widget.onRefresh != null
        ? AppRefresher(onRefresh: widget.onRefresh, child: listView)
        : listView;
  }

  ListView _buildNormalList() {
    return ListView.builder(
      scrollDirection: widget.scrollDirection,
      controller: _scrollController,
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      itemCount: _allItems.length + (_shouldShowPaginationLoader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _allItems.length) return _buildPaginationLoader();
        return widget.itemBuilder(context, _allItems[index], index);
      },
    );
  }

  ListView _buildSeparatedList() {
    return ListView.separated(
      scrollDirection: widget.scrollDirection,
      controller: _scrollController,
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      itemCount: _allItems.length + (_shouldShowPaginationLoader ? 1 : 0),
      separatorBuilder: (context, index) {
        if (index == _allItems.length - 1 && _shouldShowPaginationLoader) {
          return const SizedBox.shrink();
        }
        return widget.separatorBuilder!(context, index);
      },
      itemBuilder: (context, index) {
        if (index == _allItems.length) return _buildPaginationLoader();
        return widget.itemBuilder(context, _allItems[index], index);
      },
    );
  }

  bool get _shouldShowPaginationLoader {
    return widget.paginatedData != null &&
        !widget.paginatedData!.last &&
        (_isLoadingMore || (widget.isLoading && _allItems.isNotEmpty));
  }

  Widget _buildPaginationLoader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Center(
        child: widget.paginationLoadingIndicator ?? const LoadingIndicator(size: 28.0),
      ),
    );
  }
}
