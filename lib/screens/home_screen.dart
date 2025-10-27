// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/news_service.dart';
import 'article_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NewsService _service = NewsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<Article> _articles = [];
  int _page = 1;
  final int _pageSize = 20;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;
  String? _query;

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _page = 1;
      _articles = [];
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final fetched = _query == null || _query!.isEmpty
          ? await _service.fetchTopHeadlines(page: _page, pageSize: _pageSize)
          : await _service.searchArticles(query: _query!, page: _page, pageSize: _pageSize);

      setState(() {
        if (fetched.length < _pageSize) _hasMore = false;
        _page += 1;
        _articles.addAll(fetched);
      });
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _onRefresh() async {
    await _loadInitial();
  }

  void _onSearch() {
    setState(() {
      _query = _searchController.text.trim();
      _page = 1;
      _articles = [];
      _hasMore = true;
    });
    _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News Reader'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refresh',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _onSearch(),
                    decoration: InputDecoration(
                      hintText: 'Search news...',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          if ((_query ?? '').isNotEmpty) {
                            setState(() { _query = null; _page = 1; _articles = []; _hasMore = true; });
                            _loadMore();
                          }
                        },
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null && _articles.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(child: Text('Error: $_error')),
          )
        ],
      );
    }

    if (_articles.isEmpty && _isLoading) {
      // Initial loading
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (context, index) => const ListTile(title: LinearProgressIndicator()),
      );
    }

    if (_articles.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('No articles found. Pull down to refresh or search.'))
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _articles.length + 1, // extra for loader/ end
      itemBuilder: (context, index) {
        if (index == _articles.length) {
          if (_isLoading) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (!_hasMore) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: Text('No more articles')),
            );
          } else if (_error != null) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(child: Text('Error loading more: $_error')),
            );
          } else {
            return const SizedBox.shrink();
          }
        }

        final a = _articles[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: a.urlToImage != null
                ? Hero(
                    tag: a.urlToImage!,
                    child: Image.network(a.urlToImage!, width: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image)),
                  )
                : const CircleAvatar(child: Icon(Icons.article)),
            title: Text(a.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(a.sourceName ?? ''),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ArticleDetailPage(article: a)));
            },
          ),
        );
      },
    );
  }
}
