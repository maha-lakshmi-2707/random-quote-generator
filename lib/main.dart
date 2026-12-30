
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Quote Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const QuoteHomePage(),
    );
  }
}

class QuoteHomePage extends StatefulWidget {
  const QuoteHomePage({super.key});

  @override
  State<QuoteHomePage> createState() => _QuoteHomePageState();
}

class _QuoteHomePageState extends State<QuoteHomePage> {
  final List<Map<String, String>> quotes = [
  {
    'quote': 'Believe in yourself and keep moving forward.',
    'author': 'Unknown',
  },
  {
    'quote': 'Dream big and dare to fail.',
    'author': 'Norman Vaughan',
  },
  {
    'quote': 'Great things take time. Keep going.',
    'author': 'Unknown',
  },
  {
    'quote': 'Success is the sum of small efforts.',
    'author': 'Robert Collier',
  },
];

int currentQuoteIndex = 0;
List<Map<String, String>> favorites = [];
void generateRandomQuote() {
  setState(() {
    currentQuoteIndex = Random().nextInt(quotes.length);
  });
}
void shareQuote() {
  final currentQuote = quotes[currentQuoteIndex];

  final text =
      '"${currentQuote['quote']}"\n- ${currentQuote['author']}';

  SharePlus.instance.share(
    ShareParams(text: text),
  );
}
void addToFavorites() {
  final currentQuote = quotes[currentQuoteIndex];

  setState(() {
    if (!favorites.contains(currentQuote)) {
      favorites.add(currentQuote);
    }
  });

  saveFavorites();
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
  title: const Text('Daily Quotes'),
  centerTitle: true,
  actions: [
    IconButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FavoritesPage(
              favorites: favorites,
            ),
          ),
        );
      },
      icon: const Icon(Icons.favorite),
    ),
  ],
),






      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.format_quote,
                size: 60,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 20),
              const Text(
                'Your daily dose of inspiration!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
            Text(
  '"${quotes[currentQuoteIndex]['quote']}"',
  textAlign: TextAlign.center,
  style: const TextStyle(fontSize: 18),
),
              const SizedBox(height: 10),
              Text(
  '- ${quotes[currentQuoteIndex]['author']}',
  style: const TextStyle(fontSize: 16),
),
              const SizedBox(height: 30),
              ElevatedButton(
  onPressed: generateRandomQuote,
  child: const Text('New Quote'),
),


const SizedBox(height: 15),

ElevatedButton.icon(
  onPressed: addToFavorites,
  icon: const Icon(Icons.favorite),
  label: const Text('Add to Favorites'),
),
  
const SizedBox(height: 15),

ElevatedButton.icon(
  onPressed: shareQuote,
  icon: const Icon(Icons.share),
  label: const Text('Share Quote'),
),
            ],
          ),
        ),
      ),
    );
  }

  @override
void initState() {
  super.initState();
  loadFavorites();
}

Future<void> loadFavorites() async {
  final prefs = await SharedPreferences.getInstance();

  final savedFavorites = prefs.getString('favorites');

  if (savedFavorites != null) {
    setState(() {
      favorites = List<Map<String, String>>.from(
        (jsonDecode(savedFavorites) as List).map(
          (item) => Map<String, String>.from(item),
        ),
      );
    });
  }
}

Future<void> saveFavorites() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(
    'favorites',
    jsonEncode(favorites),
  );
}
}



class FavoritesPage extends StatefulWidget {
  final List<Map<String, String>> favorites;

  const FavoritesPage({
    super.key,
    required this.favorites,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        centerTitle: true,
      ),
      body: widget.favorites.isEmpty
          ? const Center(
              child: Text('No favorite quotes yet!'),
            )
          : ListView.builder(
              itemCount: widget.favorites.length,
              itemBuilder: (context, index) {
                final quote = widget.favorites[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                    title: Text('"${quote['quote']}"'),
                    subtitle: Text('- ${quote['author']}'),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () async {
  setState(() {
    widget.favorites.removeAt(index);
  });

  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(
    'favorites',
    jsonEncode(widget.favorites),
  );
},
                    ),
                  ),
                );
              },
            ),
    );
  }
}
