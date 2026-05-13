// ============================================================
// FILE: lib/screens/home_screen.dart
// PROJECT: E-Kitaab – AI-Powered Online Book Store
// SCREEN 3 OF 7: Home Screen
// DESCRIPTION: Search bar, Featured Books (Horizontal ListView),
//              Categories GridView (Islamic, Tech, Fiction, etc.)
// STATE MANAGEMENT: Riverpod (cartProvider)
// NAVIGATION: GoRouter → '/book', '/cart', '/ai', '/profile'
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
//import 'models/book_model.dart';
//import 'providers/cart_provider.dart';

// ── Home Screen Widget (ConsumerWidget for Riverpod) ─────────
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Search controller
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch cart state from Riverpod provider
    final cartItems = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),

      //  AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFF004D40),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.menu_book_rounded,
                color: Color(0xFFFFD700), size: 26),
            SizedBox(width: 8),
            Text(
              'E-Kitaab',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontWeight: FontWeight.w800,
                fontSize: 22,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          // AI Helper button
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: Color(0xFFFFD700)),
            tooltip: 'AI Book Helper',
            onPressed: () => context.go('/ai'),
          ),
          // Cart button with item count badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: Color(0xFFFFD700)),
                onPressed: () => context.go('/cart'),
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${cartItems.length}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Profile button
          IconButton(
            icon: const Icon(Icons.person_outline, color: Color(0xFFFFD700)),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),

      //  Body
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header + Search Bar ────────────────────────
            _buildHeader(),

            // ── Featured Books (Horizontal ListView) ───────
            _buildSectionTitle('📖 Featured Books', onSeeAll: () {}),
            _buildFeaturedBooks(),

            const SizedBox(height: 8),

            // ── Categories (GridView) ───────────────────────
            _buildSectionTitle('📚 Categories', onSeeAll: () {}),
            _buildCategoriesGrid(),

            const SizedBox(height: 4),

            // ── Popular Books ───────────────────────────────
            _buildSectionTitle('🔥 Popular Right Now', onSeeAll: () {}),
            _buildPopularBooks(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Widget: Header with greeting + search bar ─────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF004D40),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting text
          const Text(
            'Good Morning! 👋',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 4),
          const Text(
            'What will you read today?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search books, authors...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search,
                    color: Color(0xFFFFD700), size: 22),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close,
                      color: Colors.white38, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget: Section Title with "See All" button ───────────
  Widget _buildSectionTitle(String title, {required VoidCallback onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: const Text(
              'See All',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget: Featured Books Horizontal ListView ────────────
  Widget _buildFeaturedBooks() {
    // Filter books based on search query
    final books = _searchQuery.isEmpty
        ? featuredBooks
        : featuredBooks
        .where((b) =>
    b.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        b.author.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (books.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('No books found 😔',
            style: TextStyle(color: Colors.white38)),
      );
    }

    return SizedBox(
      height: 230,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: books.length,
        itemBuilder: (context, index) {
          return _buildFeaturedBookCard(books[index]);
        },
      ),
    );
  }

  // ── Widget: Single Featured Book Card ─────────────────────
  Widget _buildFeaturedBookCard(BookModel book) {
    return GestureDetector(
      onTap: () => context.go('/book/${book.id}'),
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book cover image (picsum placeholder)
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                book.coverUrl,
                height: 145,
                width: double.infinity,
                fit: BoxFit.cover,
                // Show loading indicator while image loads
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    height: 145,
                    color: const Color(0xFF004D40),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFD700),
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  height: 145,
                  color: const Color(0xFF004D40),
                  child: const Icon(Icons.book, color: Color(0xFFFFD700), size: 40),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book title
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Author name
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  // Price + Rating row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs ${book.price}',
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              color: Color(0xFFFFD700), size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${book.rating}',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget: Categories Horizontal ListView (Moveable & Small) ───────
  Widget _buildCategoriesGrid() {
    return SizedBox(
      height: 110, // Height thori si badha di hai shadow ke liye
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        // BouncingScrollPhysics se scroll smooth ho jata hai
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: bookCategories.length,
        itemBuilder: (context, index) {
          return _buildCategoryCard(bookCategories[index]);
        },
      ),
    );
  }
  // ── Widget: Single Category Card (Chota aur Pyara Design) ──────────
  Widget _buildCategoryCard(BookCategory category) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to category screen
      },
      child: Container(
        width: 100, // Box ki width choti kar di
        margin: const EdgeInsets.only(right: 12), // Boxes ke darmiyan gap
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              category.color.withOpacity(0.9),
              category.color.withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: category.color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(
              category.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }



  // ── Widget: Popular Books vertical list ───────────────────
  Widget _buildPopularBooks() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: popularBooks.length,
      itemBuilder: (context, index) {
        return _buildPopularBookTile(popularBooks[index]);
      },
    );
  }

  // ── Widget: Single Popular Book Tile ──────────────────────
  Widget _buildPopularBookTile(BookModel book) {
    return GestureDetector(
      onTap: () => context.go('/book/${book.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            // Book thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                book.coverUrl,
                width: 60,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 60,
                  height: 80,
                  color: const Color(0xFF004D40),
                  child: const Icon(Icons.book,
                      color: Color(0xFFFFD700), size: 28),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Book info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(book.author,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 12)),
                  const SizedBox(height: 6),
                  // Category chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF004D40),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      book.category,
                      style: const TextStyle(
                          color: Color(0xFFFFD700), fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),

            // Price + Arrow
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Rs ${book.price}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star,
                        color: Color(0xFFFFD700), size: 13),
                    const SizedBox(width: 3),
                    Text('${book.rating}',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// ============================================================
// FILE: lib/models/book_model.dart
// DESCRIPTION: Data model for Book and Category
// ============================================================

class BookModel {
  final String id;
  final String title;
  final String author;
  final String coverUrl; // Using picsum placeholder images
  final double price;
  final double rating;
  final String description;
  final String category;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.price,
    required this.rating,
    required this.description,
    required this.category,
  });
}

class BookCategory {
  final String name;
  final String emoji;
  final Color color;

  const BookCategory({
    required this.name,
    required this.emoji,
    required this.color,
  });
}


// ============================================================
// SAMPLE DATA: Featured Books, Popular Books, Categories
// Using https://picsum.photos/ for placeholder images
// ============================================================

// Featured books list
final List<BookModel> featuredBooks = [
  BookModel(
    id: '1',
    title: 'The Quran',
    author: 'Allah SWT',
    coverUrl: 'https://picsum.photos/seed/quran/300/400',
    price: 500,
    rating: 5.0,
    description: 'The holy book of Islam, a complete guide to life.',
    category: 'Islamic',
  ),
  BookModel(
    id: '2',
    title: 'Clean Code',
    author: 'Robert C. Martin',
    coverUrl: 'https://picsum.photos/seed/code/300/400',
    price: 1200,
    rating: 4.8,
    description: 'A handbook of agile software craftsmanship.',
    category: 'Tech',
  ),
  BookModel(
    id: '3',
    title: 'Atomic Habits',
    author: 'James Clear',
    coverUrl: 'https://picsum.photos/seed/habits/300/400',
    price: 950,
    rating: 4.9,
    description: 'Tiny changes, remarkable results.',
    category: 'Self-Help',
  ),
  BookModel(
    id: '4',
    title: 'Harry Potter',
    author: 'J.K. Rowling',
    coverUrl: 'https://picsum.photos/seed/harry/300/400',
    price: 800,
    rating: 4.7,
    description: 'The magical world of Hogwarts.',
    category: 'Fiction',
  ),
  BookModel(
    id: '5',
    title: 'Flutter in Action',
    author: 'Eric Windmill',
    coverUrl: 'https://picsum.photos/seed/flutter/300/400',
    price: 1500,
    rating: 4.6,
    description: 'Build beautiful apps with Flutter.',
    category: 'Tech',
  ),
];

// Popular books list
final List<BookModel> popularBooks = [
  BookModel(
    id: '6',
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    coverUrl: 'https://picsum.photos/seed/alchemist/300/400',
    price: 750,
    rating: 4.8,
    description: 'A journey of self-discovery and destiny.',
    category: 'Fiction',
  ),
  BookModel(
    id: '7',
    title: 'Riyaz Us Saliheen',
    author: 'Imam Nawawi',
    coverUrl: 'https://picsum.photos/seed/riyaz/300/400',
    price: 600,
    rating: 4.9,
    description: 'Gardens of the Righteous — Hadith collection.',
    category: 'Islamic',
  ),
  BookModel(
    id: '8',
    title: 'Deep Work',
    author: 'Cal Newport',
    coverUrl: 'https://picsum.photos/seed/deepwork/300/400',
    price: 880,
    rating: 4.7,
    description: 'Rules for focused success in a distracted world.',
    category: 'Self-Help',
  ),
];

// Book categories
final List<BookCategory> bookCategories = [
  BookCategory(name: 'Islamic', emoji: '🕌', color: const Color(0xFF1B5E20)),
  BookCategory(name: 'Tech', emoji: '💻', color: const Color(0xFF0D47A1)),
  BookCategory(name: 'Fiction', emoji: '📖', color: const Color(0xFF4A148C)),
  BookCategory(name: 'Self-Help', emoji: '🧠', color: const Color(0xFFE65100)),
  BookCategory(name: 'Science', emoji: '🔬', color: const Color(0xFF006064)),
  BookCategory(name: 'History', emoji: '🏛️', color: const Color(0xFF880E4F)),
];


// ============================================================
// FILE: lib/providers/cart_provider.dart
// DESCRIPTION: Riverpod provider for cart state management
// ============================================================

// Cart Provider using Riverpod StateNotifier
class CartNotifier extends StateNotifier<List<BookModel>> {
  CartNotifier() : super([]); // Cart starts empty

  // Add book to cart
  void addBook(BookModel book) {
    // Prevent duplicate entries
    if (!state.any((b) => b.id == book.id)) {
      state = [...state, book];
    }
  }

  // Remove book from cart
  void removeBook(String bookId) {
    state = state.where((b) => b.id != bookId).toList();
  }

  // Clear entire cart
  void clearCart() {
    state = [];
  }

  // Get total price
  double get totalPrice =>
      state.fold(0, (sum, book) => sum + book.price);
}

// The actual Riverpod provider — used in all screens
final cartProvider =
StateNotifierProvider<CartNotifier, List<BookModel>>(
      (ref) => CartNotifier(),
);