import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import your custom files
import '../../widgets/top_tabs.dart'; // मान लीजिए यह TopSearchBar को होस्ट करता है
import '../../widgets/filter_chip.dart';
import '../swipe_screen.dart';
import '../message.dart';
import '../buttomscreen/likepage.dart';
import '../../models/user_model.dart';

// --- Global Color Definitions ---
const Color primaryPurple = Color(0xFF8A2BE2); // Discover Page के लिए उपयोग किया गया

class DiscoverPage extends StatefulWidget {
  final bool isDemoUser;
  const DiscoverPage({Key? key,required this.isDemoUser}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String? _selectedLanguage;
  final List<String> _fixedFilters = ["All", "Online", "New Users", "Verified"];
  String _selectedFilter = "All";

  late Future<List<UserModel>> _profilesFuture;
  late Stream<List<Map<String, dynamic>>> _newLikesStream;
  final supabase = Supabase.instance.client;

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;

  int _newLikesCount = 0;
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _profilesFuture = _fetchProfiles();
    _newLikesStream = _fetchNewLikesStream();

    _loadBannerAd();
    _loadInterstitialAd();
  }

  // ---------------- Banner Ad ----------------
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // Test ID
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() {}),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Banner failed: $error');
        },
      ),
    )..load();
  }

  // ---------------- Interstitial ----------------
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/1033173712', // Test ID
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;
          debugPrint("Interstitial loaded ✅");

          // Show automatically once loaded
          _showInterstitialAd();
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint("Interstitial failed: $error");
          _isInterstitialAdReady = false;
        },
      ),
    );
  }

  void _showInterstitialAd([Function()? onAdClosed]) {
    if (_isInterstitialAdReady && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitialAd(); // reload next time
          if (onAdClosed != null) onAdClosed();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadInterstitialAd();
          if (onAdClosed != null) onAdClosed();
        },
      );

      _interstitialAd!.show();
      _interstitialAd = null;
      _isInterstitialAdReady = false;
    } else {
      debugPrint("Interstitial not ready 🚫");
      if (onAdClosed != null) onAdClosed();
    }
  }

  // ---------------- Supabase Fetch ----------------
  Future<List<UserModel>> _fetchProfiles() async {
    final currentUserId = widget.isDemoUser
        ? '95ea97ca-2949-401c-9b09-eef5c3c219b3'
        : supabase.auth.currentUser?.id;
    if (currentUserId == null) return [];

    final response = await supabase.from('users').select().neq('id', currentUserId);
    if (response == null) return [];

    return List<Map<String, dynamic>>.from(response)
        .map((map) => UserModel.fromJson(map))
        .toList();
  }

  Stream<List<Map<String, dynamic>>> _fetchNewLikesStream() {
    final currentUserId = widget.isDemoUser
        ? '95ea97ca-2949-401c-9b09-eef5c3c219b3'
        : supabase.auth.currentUser?.id;
    if (currentUserId == null) return Stream.value([]);

    return supabase
        .from('likes')
        .stream(primaryKey: ['id'])
        .eq('target_id', currentUserId)
        .order('created_at', ascending: false)
        .execute();
  }

  // ---------------- Language Filter ----------------
  void _showLanguageSelector(BuildContext context) {
    final List<String> languages = [
      "English", "Hindi", "Tamil", "Telugu", "Bengali",
      "Marathi", "Gujarati", "Punjabi", "Kannada", "Malayalam"
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Filter by Language",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              Wrap(
                spacing: 10.0,
                runSpacing: 8.0,
                children: languages.map((lang) => ChoiceChip(
                      label: Text(lang),
                      selected: _selectedLanguage == lang,
                      selectedColor: primaryPurple.withOpacity(0.1),
                      labelStyle: TextStyle(
                          color: _selectedLanguage == lang
                              ? primaryPurple
                              : Colors.black87),
                      checkmarkColor: primaryPurple,
                      onSelected: (selected) {
                        setModalState(() => _selectedLanguage = selected ? lang : null);
                        setState(() => _selectedFilter = "Language");
                        Navigator.pop(context);
                      },
                    )).toList(),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryPurple,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  child: const Text("Done",
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Build ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: TopSearchBar(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _newLikesStream,
                  builder: (context, snapshot) {
                    final allLikes = snapshot.data ?? [];
                    _newLikesCount = allLikes.where((like) => like['is_new'] == true).length;

                    return GestureDetector(
                      onTap: () => _showInterstitialAd(() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LikesPage(isDemoUser: widget.isDemoUser)),
                        );
                      }),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.favorite_border,
                              color: primaryPurple, size: 24),
                          if (_newLikesCount > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                child: Center(
                                  child: Text(
                                    _newLikesCount > 9 ? '9+' : '$_newLikesCount',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            MessageScreen(otherUserid: "username", isDemoUser: widget.isDemoUser)),
                  ),
                  child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey.shade100,
                      child: const Icon(Icons.message_rounded, color: primaryPurple)),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Language & Filter
          ShaderMask(
            shaderCallback: (Rect bounds) => const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0.0, 0.03, 0.97, 1.0],
              colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  if (_selectedLanguage != null)
                    FilterChipWidget(
                      text: _selectedLanguage!,
                      isSelected: true,
                      onTap: () => _showLanguageSelector(context),
                    ),
                  ..._fixedFilters.map((filterText) {
                    if (filterText == "All" && _selectedLanguage != null) return const SizedBox.shrink();
                    final isSelected = (_selectedLanguage == null && filterText == _selectedFilter) ||
                        (_selectedFilter == filterText && _selectedLanguage == null);
                    return FilterChipWidget(
                        text: filterText,
                        isSelected: isSelected,
                        onTap: () {
                          if (filterText == "All") {
                            _showLanguageSelector(context);
                          } else {
                            setState(() {
                              _selectedFilter = filterText;
                              _selectedLanguage = null;
                            });
                          }
                        });
                  }).toList(),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Colors.grey),

          // Banner Ad
          if (_bannerAd != null)
            Container(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              alignment: Alignment.center,
              child: AdWidget(ad: _bannerAd!),
            ),

          // Swipe Screen
          FutureBuilder<List<UserModel>>(
            future: _profilesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Expanded(
                    child: Center(child: CircularProgressIndicator(color: primaryPurple)));
              }
              if (snapshot.hasError) {
                return Expanded(
                    child: Center(child: Text("Error loading profiles: ${snapshot.error}")));
              }
              final users = snapshot.data ?? [];
              if (users.isEmpty) {
                return const Expanded(
                    child: Center(child: Text("No users found based on filters.")));
              }
              return Expanded(
  child: SwipeScreen(
    users: users,
    onEndReached: () {
      // Show Interstitial ad when user reaches last card
      if (_isInterstitialAdReady) {
        _showInterstitialAd();
      }
    },
  ),
)
;
            },
          ),
        ],
      ),
    );
  }
}
