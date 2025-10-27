// lib/screens/article_detail.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';

class ArticleDetailPage extends StatelessWidget {
  final Article article;
  const ArticleDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(article.sourceName ?? 'Article'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.urlToImage != null)
              Hero(
                tag: article.urlToImage!,
                child: Image.network(article.urlToImage!,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox()),
              ),
            const SizedBox(height: 12),
            Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(article.publishedAt != null ? article.publishedAt!.toLocal().toString() : ''),
            const SizedBox(height: 12),
            if (article.description != null)
              Text(article.description!, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            if (article.content != null) Text(article.content!),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () async {
                if (article.url == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No URL available')));
                  return;
                }
                final uri = Uri.parse(article.url!);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open URL')));
                }
              },
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Open in browser'),
            ),
          ],
        ),
      ),
    );
  }
}
