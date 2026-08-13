import 'package:flutter/material.dart';

class BookDetailsPage extends StatelessWidget {
  const BookDetailsPage({super.key, required this.bookId});

  static const routeName = '/book_details';

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('BookDetailsPage')));
  }
}
