import 'package:flutter/material.dart';
import '../../models/news.dart';
import '../../services/news_service.dart';

class NewsScreen extends StatefulWidget {
  @override
  _NewsScreenState createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final NewsService _newsService = NewsService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(text: 'الكل'),
              Tab(text: 'سياسة'),
              Tab(text: 'اقتصاد'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildNewsFuture(_newsService.fetchAllNews()),
              _buildNewsFuture(_newsService.fetchPoliticalNews()),
              _buildNewsFuture(_newsService.fetchEconomicNews()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNewsFuture(Future<List<News>> newsFuture) {
    return FutureBuilder<List<News>>(
      future: newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('حدث خطأ: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('لا توجد أخبار'));
        }

        final newsList = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {}); // لإعادة تحميل الأخبار
          },
          child: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
            itemCount: newsList.length,
            itemBuilder: (context, index) {
              final news = newsList[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 6.0),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(12),
                  title: Text(
                    news.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      news.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  trailing: Text(
                    news.date,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
