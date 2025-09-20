import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news.dart';

class NewsService {
  static const String _baseUrl =
      'https://68cc612e716562cf5077631d.mockapi.io/api/v1';

  Future<List<News>> fetchPoliticalNews() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/news'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) => News.fromJson({...json, 'category': 'political'}))
            .toList();
      } else {
        throw Exception('Failed to load political news');
      }
    } catch (e) {
      throw Exception('Error fetching political news: $e');
    }
  }

  Future<List<News>> fetchEconomicNews() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/economicNews'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) => News.fromJson({...json, 'category': 'economic'}))
            .toList();
      } else {
        throw Exception('Failed to load economic news');
      }
    } catch (e) {
      throw Exception('Error fetching economic news: $e');
    }
  }

  Future<List<News>> fetchAllNews() async {
    try {
      final politicalFuture = fetchPoliticalNews();
      final economicFuture = fetchEconomicNews();

      final results = await Future.wait([politicalFuture, economicFuture]);

      List<News> allNews = [];
      allNews.addAll(results[0]);
      allNews.addAll(results[1]);

      return allNews;
    } catch (e) {
      throw Exception('Error fetching all news: $e');
    }
  }
}
