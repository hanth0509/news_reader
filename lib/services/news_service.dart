// lib/services/news_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/article.dart';

class NewsService {
  final String? _apiKey = dotenv.env['NEWSAPI_KEY'];

  NewsService();

  Uri _topHeadlinesUri({required int page, required int pageSize, String country = 'us'}) {
    return Uri.https('newsapi.org', '/v2/top-headlines', {
      'apiKey': _apiKey,
      'country': country,
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    });
  }

  Uri _searchUri({required String q, required int page, required int pageSize}) {
    return Uri.https('newsapi.org', '/v2/everything', {
      'apiKey': _apiKey,
      'q': q,
      'page': page.toString(),
      'pageSize': pageSize.toString(),
      'sortBy': 'publishedAt',
      // 'language': 'en', // optional
    });
  }

  Future<List<Article>> fetchTopHeadlines({int page = 1, int pageSize = 20, String country = 'us'}) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('Missing NEWSAPI_KEY in .env');
    }
    final uri = _topHeadlinesUri(page: page, pageSize: pageSize, country: country);
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('News API error: ${resp.statusCode}');
    }
    final Map<String, dynamic> j = jsonDecode(resp.body);
    if (j['status'] != 'ok') {
      throw Exception('News API returned error: ${j['message'] ?? 'unknown'}');
    }
    final List articlesJson = j['articles'] as List;
    return articlesJson.map((a) => Article.fromJson(a)).toList();
  }

  Future<List<Article>> searchArticles({required String query, int page = 1, int pageSize = 20}) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('Missing NEWSAPI_KEY in .env');
    }
    final uri = _searchUri(q: query, page: page, pageSize: pageSize);
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('News API error: ${resp.statusCode}');
    }
    final Map<String, dynamic> j = jsonDecode(resp.body);
    if (j['status'] != 'ok') {
      throw Exception('News API returned error: ${j['message'] ?? 'unknown'}');
    }
    final List articlesJson = j['articles'] as List;
    return articlesJson.map((a) => Article.fromJson(a)).toList();
  }
}
