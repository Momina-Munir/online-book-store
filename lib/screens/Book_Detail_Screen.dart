import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'home_screen.dart'; // Featured/Popular books data ke liye

class BookDetailScreen extends ConsumerWidget {
  final String bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Book ID ki madad se sahi book find karein
    final book = [...featuredBooks, ...popularBooks].firstWhere(
          (b) => b.id == bookId,
      orElse: () => featuredBooks[0],
    );

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            // Pehle check karein ke kya wapas jane ka rasta maujood hai
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              // Agar pop nahi ho raha, toh zabardasti Home par bhej dein
              context.go('/home');
            }
          },
        ),
        title: const Text('Book Details', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Book Cover
            Container(
              height: 300,
              width: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(book.coverUrl, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 25),

            // Book Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  Text(book.author, style: const TextStyle(color: Colors.white54, fontSize: 16)),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
                      Text(' ${book.rating}', style: const TextStyle(color: Colors.white)),
                      const Spacer(),
                      Text('Rs ${book.price}', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text('About this book', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(book.description, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
      // Add to Cart Button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF004D40),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: () {
            ref.read(cartProvider.notifier).addBook(book);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Added to Cart! 🛒')),
            );
          },
          child: const Text('Add to Cart', style: TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ),
    );
  }
}