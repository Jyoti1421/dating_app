import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// 💜 Global Color Definition (Medium Purple)
const Color primaryMediumPurple = Color(0xFF9370DB);

// This is a simple data model for the reel, matching your DB structure
class Reel {
  final String videoUrl;
  final String caption;
  final String userId;

  Reel({
    required this.videoUrl,
    required this.caption,
    required this.userId,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      videoUrl: json['video_url'] as String,
      caption: json['caption'] as String,
      userId: json['user_id'] as String,
    );
  }
}

class ReelVideoPlayer extends StatefulWidget {
  final Reel reel;

  const ReelVideoPlayer({super.key, required this.reel});

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize the controller with the video URL
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl))
      ..initialize().then((_) {
        // Ensure the first frame is shown and play the video
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
        _controller.setLooping(true);
      }).catchError((error) {
        // Handle any errors during initialization
        print("Video Initialization Error: $error");
        setState(() {
          _isInitialized = false;
        });
      });
  }

  // --- Toggle Play/Pause on Tap ---
  void _togglePlayPause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {}); // Rebuild to show/hide the play icon
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayPause,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Video Player
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover, // Ensures video covers the full screen area
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: _isInitialized
                    ? VideoPlayer(_controller)
                // 💜 Loaidng Indicator Color Changed
                    : const Center(child: CircularProgressIndicator(color: primaryMediumPurple)),
              ),
            ),
          ),

          // 2. Play/Pause Overlay Icon
          if (!_controller.value.isPlaying)
            Icon(
              Icons.play_arrow,
              size: 80.0,
              color: Colors.white.withOpacity(0.8),
            ),

          // 3. User Info and Caption Overlay (Bottom Left)
          Positioned(
            bottom: 20,
            left: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Displaying User ID as a placeholder for username
                Text(
                  '@${widget.reel.userId.substring(0, 8)}...', // Shortened User ID
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                    shadows: [Shadow(blurRadius: 5.0, color: Colors.black)],
                  ),
                ),
                const SizedBox(height: 5),
                // Caption
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.75, // Cap width for long captions
                  child: Text(
                    widget.reel.caption,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      shadows: [Shadow(blurRadius: 5.0, color: Colors.black)],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // 4. Action Buttons (Right side - placeholder)
          const Positioned(
            right: 10,
            bottom: 50,
            child: Column(
              children: [
                Icon(Icons.favorite, color: Colors.white, size: 30),
                Text('12K', style: TextStyle(color: Colors.white)),
                SizedBox(height: 15),
                Icon(Icons.comment, color: Colors.white, size: 30),
                Text('300', style: TextStyle(color: Colors.white)),
                SizedBox(height: 15),
                Icon(Icons.share, color: Colors.white, size: 30),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}