import 'package:dating_app/screens/gamescreen/MemoryMatch.dart';
import 'package:dating_app/screens/gamescreen/slidePuzzle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Haptic Feedback के लिए
import 'tictactoeapp.dart'; // ✅ आपका TicTacToe game

class GamingPage extends StatefulWidget {
  const GamingPage({Key? key}) : super(key: key);

  @override
  State<GamingPage> createState() => _GamingPageState();
}

class _GamingPageState extends State<GamingPage> with SingleTickerProviderStateMixin {
  int _selectedTab = 0;

  final List<Map<String, dynamic>> games = [
    {'name': 'Tic-Tac-Toe', 'icon': Icons.close, 'color': Colors.redAccent.shade700},
    {'name': 'Memory Match', 'icon': Icons.memory, 'color': Colors.blueAccent.shade700},
    {'name': 'Puzzle Slider', 'icon': Icons.extension, 'color': Colors.orange.shade700},
    {'name': 'Flappy Bird Clone', 'icon': Icons.flight_takeoff, 'color': Colors.green.shade700},
  ];

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedTab = index;
      // TODO: handle navigation for bottom nav
    });
  }

  void _openGame(String gameName) {
    HapticFeedback.mediumImpact(); // 👆 हल्का वाइब्रेशन

    if (gameName == "Tic-Tac-Toe") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TicTacToeGame()), // ✅ TicTacToe open
      );
    } else if (gameName == "Memory Match") {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const MemoryGameScreen()),
      );
    } else if (gameName == "Puzzle Slider") { // ❌ Name was 'slide puzzle', fixed to 'Puzzle Slider'
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const SliderPuzzleGame()),
      );
    } else {
      // baki ke liye abhi snackbar hi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$gameName coming soon!"),
          backgroundColor: Colors.purple,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // हल्का बैकग्राउंड
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // 🌟 AppBar को LikesPage की तरह मॉडिफाई किया गया
        centerTitle: false,
        title: const Padding(
          padding: EdgeInsets.only(left: 4.0),
          child: Text(
            "Gaming Hub",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900, // एक्स्ट्रा बोल्ड
              fontSize: 28,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0), // पैडिंग थोड़ी बढ़ाई गई
        child: GridView.builder(
          itemCount: games.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16, // स्पेसिंग बढ़ाई गई
            mainAxisSpacing: 16,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            final game = games[index];
            return _buildGameCard(game); // ✅ नया प्रोफेशनल कार्ड विजेट
          },
        ),
      ),
      // NOTE: DownButton को इस कोड में शामिल नहीं किया गया है, क्योंकि इसका उपयोग आमतौर पर BottomNavigationBar के रूप में होता है।
    );
  }

  // ------------------------------------------------------------------
  // 💎 मॉडिफाइड: प्रोफेशनल गेम कार्ड विजेट
  // ------------------------------------------------------------------

  Widget _buildGameCard(Map<String, dynamic> game) {
    return Card(
      elevation: 5, // गहरा शैडो (Shadow)
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18), // गोल किनारे
      ),
      clipBehavior: Clip.antiAlias, // InkWell के लिए
      child: InkWell( // 👆 InkWell से टैप करने पर एक अच्छा Ripple इफ़ेक्ट
        onTap: () => _openGame(game['name']),
        child: Container(
          decoration: BoxDecoration(
            // 🎨 एक ही रंग के ग्रेडिएंट को हटाकर, कंटेनर को क्लीन बनाया गया है
            color: Colors.white,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🖼️ Icon को बड़े और आकर्षक गोलाकार बैकग्राउंड में
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: game['color'].withOpacity(0.1), // बहुत हल्का बैकग्राउंड
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  game['icon'],
                  size: 40,
                  color: game['color'], // आइकॉन का रंग
                ),
              ),
              const SizedBox(height: 15),
              // 📝 गेम का नाम
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  game['name'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              // 🌟 एक छोटी लाइन जो प्रीमियम टच देती है
              const SizedBox(height: 8),
              Container(
                width: 30,
                height: 3,
                decoration: BoxDecoration(
                  color: game['color'],
                  borderRadius: BorderRadius.circular(5),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}