// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// import 'package:permission_handler/permission_handler.dart';

// // // 🔑 Your Agora credentials
// // const String appId = "4178b0d69df247b4b406ce0feb3e144e";
// // const String token =
// //     "007eJxTYNjdn7BS/vOlt+uqNcyNzj6YNZ/DbcNN1h0Prt4tdbq+1shNgcHE0NwiySDFzDIlzcjEPMkkycTALDnVIC01yTjV0MQk9eWbjxkNgYwMp29XMTEyQCCIz86QnJGYl5eaw8AAAJ5uJKM=";
// // const String channelName = "channel"; // Must be same for both users

// // class VideoCallPage extends StatefulWidget {
// //   final String otherUserId;
// //   const VideoCallPage({super.key, required this.otherUserId});

// //   @override
// //   State<VideoCallPage> createState() => _VideoCallPageState();
// // }

// // class _VideoCallPageState extends State<VideoCallPage> {
// //   RtcEngine? _engine;
// //   bool _isEngineReady = false;

// //   int? _remoteUid;
// //   bool _localUserJoined = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     initAgora();
// //   }

// //   /// 🔧 Initialize Agora Engine Safely
// //   Future<void> initAgora() async {
// //     await [Permission.camera, Permission.microphone].request();

// //     final engine = createAgoraRtcEngine();
// //     await engine.initialize(const RtcEngineContext(
// //       appId: appId,
// //       channelProfile: ChannelProfileType.channelProfileCommunication,
// //     ));

// //     await engine.enableVideo();
// //     await engine.startPreview();

// //     // 🎧 Event Listeners
// //     engine.registerEventHandler(
// //       RtcEngineEventHandler(
// //         onJoinChannelSuccess: (connection, elapsed) {
// //           setState(() => _localUserJoined = true);
// //           debugPrint("✅ Local user joined channel");
// //         },
// //         onUserJoined: (connection, remoteUid, elapsed) {
// //           setState(() => _remoteUid = remoteUid);
// //           debugPrint("👤 Remote user joined: $remoteUid");
// //         },
// //         onUserOffline: (connection, remoteUid, reason) {
// //           setState(() => _remoteUid = null);
// //           debugPrint("🚪 Remote user left: $remoteUid");
// //         },
// //       ),
// //     );

// //     // 🎥 Join the channel (same for both users)
// //     try {
// //       await engine.joinChannel(
// //         token: token,
// //         channelId: channelName, // same for both users when testing
// //         uid: 0,
// //         options: const ChannelMediaOptions(),
// //       );
// //     } catch (e) {
// //       debugPrint("❌ Error joining channel: $e");
// //     }

// //     setState(() {
// //       _engine = engine;
// //       _isEngineReady = true;
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _engine?.leaveChannel();
// //     _engine?.release();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!_isEngineReady || _engine == null) {
// //       return const Scaffold(
// //         body: Center(
// //           child: CircularProgressIndicator(color: Colors.purple),
// //         ),
// //       );
// //     }

// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Video Call")),
// //       body: Stack(
// //         children: [
// //           // Remote Video
// //           Center(
// //             child: RemoteVideo(
// //               remoteUid: _remoteUid,
// //               engine: _engine!,
// //               channelId: channelName,
// //             ),
// //           ),

// //           // Local Video Preview (small window)
// //           Align(
// //             alignment: Alignment.topLeft,
// //             child: Padding(
// //               padding: const EdgeInsets.all(8.0),
// //               child: SizedBox(
// //                 width: 120,
// //                 height: 160,
// //                 child: LocalVideo(
// //                   localUserJoined: _localUserJoined,
// //                   engine: _engine!,
// //                 ),
// //               ),
// //             ),
// //           ),

// //           // End Call Button
// //           Align(
// //             alignment: Alignment.bottomCenter,
// //             child: Padding(
// //               padding: const EdgeInsets.only(bottom: 24),
// //               child: FloatingActionButton(
// //                 backgroundColor: Colors.red,
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Icon(Icons.call_end, color: Colors.white),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // /// 📹 Local Video View
// // class LocalVideo extends StatelessWidget {
// //   final bool localUserJoined;
// //   final RtcEngine engine;

// //   const LocalVideo({
// //     super.key,
// //     required this.localUserJoined,
// //     required this.engine,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!localUserJoined) {
// //       return const Center(child: CircularProgressIndicator());
// //     }
// //     return AgoraVideoView(
// //       controller: VideoViewController(
// //         rtcEngine: engine,
// //         canvas: const VideoCanvas(uid: 0),
// //       ),
// //     );
// //   }
// // }

// // /// 👀 Remote Video View
// // class RemoteVideo extends StatelessWidget {
// //   final int? remoteUid;
// //   final RtcEngine engine;
// //   final String channelId;

// //   const RemoteVideo({
// //     super.key,
// //     required this.remoteUid,
// //     required this.engine,
// //     required this.channelId,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (remoteUid == null) {
// //       return const Text(
// //         "Waiting for other user to join...",
// //         style: TextStyle(fontSize: 16, color: Colors.grey),
// //       );
// //     }
// //     return AgoraVideoView(
// //       controller: VideoViewController.remote(
// //         rtcEngine: engine,
// //         canvas: VideoCanvas(uid: remoteUid),
// //         connection: RtcConnection(channelId: channelId),
// //       ),
// //     );
// //   }
// // }
// // import 'package:flutter/material.dart';
// // import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// // import 'package:permission_handler/permission_handler.dart';

// // // 🔑 Your Agora credentials
// // const String appId = "4178b0d69df247b4b406ce0feb3e144e";
// // const String token =
// //     "007eJxTYNjdn7BS/vOlt+uqNcyNzj6YNZ/DbcNN1h0Prt4tdbq+1shNgcHE0NwiySDFzDIlzcjEPMkkycTALDnVIC01yTjV0MQk9eWbjxkNgYwMp29XMTEyQCCIz86QnJGYl5eaw8AAAJ5uJKM=";
// // const String channelName = "channel"; // Must be same for both users

// // class VideoCallPage extends StatefulWidget {
// //   final String otherUserId;
// //   const VideoCallPage({super.key, required this.otherUserId});

// //   @override
// //   State<VideoCallPage> createState() => _VideoCallPageState();
// // }

// // class _VideoCallPageState extends State<VideoCallPage> {
// //   RtcEngine? _engine;
// //   bool _isEngineReady = false;

// //   int? _remoteUid;
// //   bool _localUserJoined = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     initAgora();
// //   }

// //   /// 🔧 Initialize Agora Engine Safely
// //   Future<void> initAgora() async {
// //     await [Permission.camera, Permission.microphone].request();

// //     final engine = createAgoraRtcEngine();
// //     await engine.initialize(const RtcEngineContext(
// //       appId: appId,
// //       channelProfile: ChannelProfileType.channelProfileCommunication,
// //     ));

// //     await engine.enableVideo();
// //     await engine.startPreview();

// //     // 🎧 Event Listeners
// //     engine.registerEventHandler(
// //       RtcEngineEventHandler(
// //         onJoinChannelSuccess: (connection, elapsed) {
// //           setState(() => _localUserJoined = true);
// //           debugPrint("✅ Local user joined channel");
// //         },
// //         onUserJoined: (connection, remoteUid, elapsed) {
// //           setState(() => _remoteUid = remoteUid);
// //           debugPrint("👤 Remote user joined: $remoteUid");
// //         },
// //         onUserOffline: (connection, remoteUid, reason) {
// //           setState(() => _remoteUid = null);
// //           debugPrint("🚪 Remote user left: $remoteUid");
// //         },
// //       ),
// //     );

// //     // 🎥 Join the channel (same for both users)
// //     try {
// //       await engine.joinChannel(
// //         token: token,
// //         channelId: channelName, // same for both users when testing
// //         uid: 0,
// //         options: const ChannelMediaOptions(),
// //       );
// //     } catch (e) {
// //       debugPrint("❌ Error joining channel: $e");
// //     }

// //     setState(() {
// //       _engine = engine;
// //       _isEngineReady = true;
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _engine?.leaveChannel();
// //     _engine?.release();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!_isEngineReady || _engine == null) {
// //       return const Scaffold(
// //         body: Center(
// //           child: CircularProgressIndicator(color: Colors.purple),
// //         ),
// //       );
// //     }

// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Video Call")),
// //       body: Stack(
// //         children: [
// //           // Remote Video
// //           Center(
// //             child: RemoteVideo(
// //               remoteUid: _remoteUid,
// //               engine: _engine!,
// //               channelId: channelName,
// //             ),
// //           ),

// //           // Local Video Preview (small window)
// //           Align(
// //             alignment: Alignment.topLeft,
// //             child: Padding(
// //               padding: const EdgeInsets.all(8.0),
// //               child: SizedBox(
// //                 width: 120,
// //                 height: 160,
// //                 child: LocalVideo(
// //                   localUserJoined: _localUserJoined,
// //                   engine: _engine!,
// //                 ),
// //               ),
// //             ),
// //           ),

// //           // End Call Button
// //           Align(
// //             alignment: Alignment.bottomCenter,
// //             child: Padding(
// //               padding: const EdgeInsets.only(bottom: 24),
// //               child: FloatingActionButton(
// //                 backgroundColor: Colors.red,
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Icon(Icons.call_end, color: Colors.white),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // /// 📹 Local Video View
// // class LocalVideo extends StatelessWidget {
// //   final bool localUserJoined;
// //   final RtcEngine engine;

// //   const LocalVideo({
// //     super.key,
// //     required this.localUserJoined,
// //     required this.engine,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!localUserJoined) {
// //       return const Center(child: CircularProgressIndicator());
// //     }
// //     return AgoraVideoView(
// //       controller: VideoViewController(
// //         rtcEngine: engine,
// //         canvas: const VideoCanvas(uid: 0),
// //       ),
// //     );
// //   }
// // }

// // /// 👀 Remote Video View
// // class RemoteVideo extends StatelessWidget {
// //   final int? remoteUid;
// //   final RtcEngine engine;
// //   final String channelId;

// //   const RemoteVideo({
// //     super.key,
// //     required this.remoteUid,
// //     required this.engine,
// //     required this.channelId,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (remoteUid == null) {
// //       return const Text(
// //         "Waiting for other user to join...",
// //         style: TextStyle(fontSize: 16, color: Colors.grey),
// //       );
// //     }
// //     return AgoraVideoView(
// //       controller: VideoViewController.remote(
// //         rtcEngine: engine,
// //         canvas: VideoCanvas(uid: remoteUid),
// //         connection: RtcConnection(channelId: channelId),
// //       ),
// //     );
// //   }
// // }


// const String appId = 'fdf45ab1781d46d6af75fd6254434a70';
// const String token =
//     '007eJxTYPAVmfmuR1Spbl+r/c6Ir1Pv9Hb9jVhpV88z6fcflbDimecUGNJS0kxME5MMzS0MU0zMUswS08xN01LMjExNTIxNEs0NEvU/ZTQEMjLc33KVhZEBAkF8FoaS1OISBgYAw0Qhpg==';
// const String channelName = 'test';

// class VideoCallPage extends StatefulWidget {
//   const VideoCallPage({Key? key}) : super(key: key);

//   @override
//   _VideoCallPageState createState() => _VideoCallPageState();
// }

// class _VideoCallPageState extends State<VideoCallPage> {
//   int? _remoteUid;
//   bool _localUserJoined = false;
//   RtcEngine? _engine;

//   @override
//   void initState() {
//     super.initState();
//     initAgora();
//   }

//   Future<void> initAgora() async {
//     // Request permissions for mobile
//     if (!kIsWeb) {
//       await [Permission.camera, Permission.microphone].request();
//     }

//     // Create engine
//     _engine = createAgoraRtcEngine();
//     await _engine!.initialize(RtcEngineContext(appId: appId));

//     // Set channel profile and client role
//     await _engine!.setChannelProfile(ChannelProfileType.channelProfileLiveBroadcasting);
//     await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

//     // Register event handlers
//     _engine!.registerEventHandler(
//       RtcEngineEventHandler(
//         onJoinChannelSuccess: (connection, elapsed) {
//           debugPrint('Local user joined channel');
//           setState(() {
//             _localUserJoined = true;
//           });
//         },
//         onUserJoined: (connection, remoteUid, elapsed) {
//           debugPrint('Remote user joined: $remoteUid');
//           setState(() {
//             _remoteUid = remoteUid;
//           });
//         },
//         onUserOffline: (connection, remoteUid, reason) {
//           debugPrint('Remote user left: $remoteUid');
//           setState(() {
//             _remoteUid = null;
//           });
//         },
//         onError: (err, msg) {
//           debugPrint('Agora error: $err, $msg');
//         },
//       ),
//     );

//     // Enable video
//     await _engine!.enableVideo();

//     // Start preview for mobile
//     if (!kIsWeb) {
//       await _engine!.startPreview();
//     }

//     // Join channel
//     await _engine!.joinChannel(
//       token: token,
//       channelId: channelName,
//       uid: 0,
//       options: const ChannelMediaOptions(
//         publishCameraTrack: true,
//         publishMicrophoneTrack: true,
//         clientRoleType: ClientRoleType.clientRoleBroadcaster,
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     if (_engine != null) {
//       _engine!.leaveChannel();
//       _engine!.release();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Remote video
//           Center(
//             child: _remoteUid != null
//                 ? AgoraVideoView(
//                     controller: VideoViewController.remote(
//                       rtcEngine: _engine!,
//                       canvas: VideoCanvas(uid: _remoteUid),
//                       connection: const RtcConnection(channelId: channelName),
//                     ),
//                   )
//                 : const Text(
//                     'Waiting for remote user to join...',
//                     textAlign: TextAlign.center,
//                   ),
//           ),
//           // Local video preview
//           Align(
//             alignment: Alignment.topLeft,
//             child: SizedBox(
//               width: 120,
//               height: 160,
//               child: _localUserJoined
//                   ? AgoraVideoView(
//                       controller: VideoViewController(
//                         rtcEngine: _engine!,
//                         canvas: const VideoCanvas(uid: 0),
//                       ),
//                     )
//                   : const Center(child: CircularProgressIndicator()),
//             ),
//           ),
//                     Align(
//             alignment: Alignment.bottomCenter,
//             child: Padding(
//               padding: const EdgeInsets.only(bottom: 24),
//               child: FloatingActionButton(
//                 backgroundColor: Colors.red,
//                 onPressed: () => Navigator.pop(context),
//                 child: const Icon(Icons.call_end, color: Colors.white),
//               ),
//             ),
//           ),
        
//         ],
//       ),
//     );
//   }
// }
