import 'package:flutter/material.dart';
import 'package:spider_router/spider_router.dart';

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  static const routeName = '/books';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.separated(
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('Book $index'),
            onTap: () {
              SpiderRouter.of(context).push('/books/$index');
            },
          );
        },
        separatorBuilder: (context, index) => SizedBox(height: 16),
        itemCount: 10,
      ),
    );
  }
}
