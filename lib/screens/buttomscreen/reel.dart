import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReelsFeedPage extends StatefulWidget {
  const ReelsFeedPage({super.key});

  @override
  State<ReelsFeedPage> createState() => _ReelsFeedPageState();
}

class _ReelsFeedPageState extends State<ReelsFeedPage> with WidgetsBindingObserver {
  final SupabaseClient supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _reels = [];
  bool _isLoading = true;
  PageController _pageController = PageController();
  int _currentPage = 0;
  Map<int, VideoPlayerController> _controllers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchReels();
    _pageController.addListener(_pageChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  // Pause videos when app goes to background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _controllers.forEach((_, controller) => controller.pause());
    } else {
      _controllers[_currentPage]?.play();
    }
  }

  void _pageChanged() {
    final page = _pageController.page?.round() ?? 0;
    if (page != _currentPage) {
      setState(() {
        _controllers[_currentPage]?.pause();
        _currentPage = page;
        _controllers[_currentPage]?.play();
      });
    }
  }

  Future<void> _fetchReels() async {
    setState(() => _isLoading = true);
    try {
      final List<dynamic> data = await supabase
          .from('reels')
          .select()
          .order('created_at', ascending: false);

      final reels = data.map((e) => e as Map<String, dynamic>).toList();

      // Initialize video controllers
      for (int i = 0; i < reels.length; i++) {
        final controller =
            VideoPlayerController.network(reels[i]['video_url'] as String);
        await controller.initialize();
        controller.setLooping(true);
        _controllers[i] = controller;
      }

      setState(() {
        _reels = reels;
      });
    } catch (e) {
      print('Error fetching reels: $e');
    } finally {
      setState(() => _isLoading = false);
      if (_controllers.containsKey(0)) _controllers[0]!.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reels.isEmpty
              ? const Center(child: Text('No reels found.'))
              : PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: _reels.length,
                  itemBuilder: (context, index) {
                    final reel = _reels[index];
                    final controller = _controllers[index];
                    return Stack(
                      children: [
                        // --- Video Player ---
                        GestureDetector(
                          onTap: () {
                            if (controller != null) {
                              setState(() {
                                controller.value.isPlaying
                                    ? controller.pause()
                                    : controller.play();
                              });
                            }
                          },
                          child: controller != null && controller.value.isInitialized
                              ? SizedBox.expand(
                                  child: FittedBox(
                                    fit: BoxFit.cover,
                                    child: SizedBox(
                                      width: controller.value.size.width,
                                      height: controller.value.size.height,
                                      child: VideoPlayer(controller),
                                    ),
                                  ),
                                )
                              : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                        ),

                        // --- Caption ---
                        Positioned(
                          left: 16,
                          bottom: 50,
                          child: Text(
                            reel['caption'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 0),
                                  blurRadius: 5,
                                  color: Colors.black87,
                                )
                              ],
                            ),
                          ),
                        ),

                        // --- Action Icons ---
                        Positioned(
                          right: 16,
                          bottom: 80,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.favorite_outline,
                                    color: Colors.white, size: 32),
                              ),
                              const SizedBox(height: 16),
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.comment_outlined,
                                    color: Colors.white, size: 32),
                              ),
                              const SizedBox(height: 16),
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.share_outlined,
                                    color: Colors.white, size: 32),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}
