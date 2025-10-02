// import 'dart:async';
// import 'package:aura_real/aura_real.dart';
// import 'package:camera/camera.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
//
// import 'dart:async';
// import 'package:aura_real/aura_real.dart';
// import 'package:camera/camera.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
//
// class FaceDetectionScreen extends StatefulWidget {
//   const FaceDetectionScreen({super.key});
//
//   @override
//   State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
// }
//
// class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
//   CameraController? _cameraController;
//   List<CameraDescription>? cameras;
//   bool _isDetecting = false;
//   bool _isCameraInitialized = false;
//   bool _isTorchOn = false;
//
//   late FaceDetector _faceDetector;
//   List<Face> _faces = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeCamera();
//     _faceDetector = FaceDetector(
//       options: FaceDetectorOptions(
//         enableContours: true,
//         enableClassification: true,
//         enableLandmarks: true,
//         performanceMode: FaceDetectorMode.fast,
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _cameraController?.dispose();
//     _faceDetector.close();
//     super.dispose();
//   }
//
//   Future<void> _initializeCamera() async {
//     try {
//       cameras = await availableCameras();
//       final front = cameras!.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.front,
//       );
//
//       _cameraController = CameraController(
//         front,
//         ResolutionPreset.medium,
//         enableAudio: false,
//       );
//
//       await _cameraController!.initialize();
//
//       // Start face detection stream
//       _startFaceDetection();
//
//       setState(() {
//         _isCameraInitialized = true;
//       });
//     } catch (e) {
//       print('Error initializing camera: $e');
//     }
//   }
//
//   void _startFaceDetection() {
//     _cameraController!.startImageStream((image) async {
//       if (_isDetecting) return;
//       _isDetecting = true;
//
//       try {
//         final inputImage = _inputImageFromCameraImage(image);
//         final faces = await _faceDetector.processImage(inputImage);
//
//         if (mounted) {
//           setState(() {
//             _faces = faces;
//           });
//         }
//       } catch (e) {
//         print('Error detecting faces: $e');
//       }
//
//       _isDetecting = false;
//     });
//   }
//
//   InputImage _inputImageFromCameraImage(CameraImage image) {
//     final WriteBuffer allBytes = WriteBuffer();
//     for (final Plane plane in image.planes) {
//       allBytes.putUint8List(plane.bytes);
//     }
//     final bytes = allBytes.done().buffer.asUint8List();
//
//     return InputImage.fromBytes(
//       bytes: bytes,
//       metadata: InputImageMetadata(
//         size: Size(image.width.toDouble(), image.height.toDouble()),
//         rotation: InputImageRotation.rotation0deg,
//         // Changed from imageRotation to rotation
//         format: InputImageFormat.nv21,
//         // Changed from inputImageFormat to format
//         bytesPerRow: image.planes.first.bytesPerRow,
//       ),
//     );
//   }
//
//   // InputImage _inputImageFromCameraImage(CameraImage image) {
//   //   final WriteBuffer allBytes = WriteBuffer();
//   //   for (final Plane plane in image.planes) {
//   //     allBytes.putUint8List(plane.bytes);
//   //   }
//   //   final bytes = allBytes.done().buffer.asUint8List();
//   //
//   //   return InputImage.fromBytes(
//   //     bytes: bytes,
//   //     inputImageData: InputImageData(
//   //       size: Size(image.width.toDouble(), image.height.toDouble()),
//   //       imageRotation: InputImageRotation.rotation0deg,
//   //       inputImageFormat: InputImageFormat.nv21,
//   //       planeData: image.planes.map((Plane plane) {
//   //         return InputImagePlaneMetadata(
//   //           bytesPerRow: plane.bytesPerRow,
//   //           height: plane.height,
//   //           width: plane.width,
//   //         );
//   //       }).toList(),
//   //     ),
//   //   );
//   // }
//
//   Future<void> _toggleTorch() async {
//     if (_cameraController == null || !_cameraController!.value.isInitialized) {
//       return;
//     }
//
//     try {
//       if (_isTorchOn) {
//         await _cameraController!.setFlashMode(FlashMode.off);
//       } else {
//         await _cameraController!.setFlashMode(FlashMode.torch);
//       }
//       setState(() {
//         _isTorchOn = !_isTorchOn;
//       });
//     } catch (e) {
//       print('Error toggling torch: $e');
//     }
//   }
//
//   Future<void> _switchCamera() async {
//     if (cameras == null || cameras!.length < 2) return;
//
//     final currentLens = _cameraController!.description.lensDirection;
//     final newCamera = cameras!.firstWhere(
//       (camera) => camera.lensDirection != currentLens,
//     );
//
//     await _cameraController!.dispose();
//
//     _cameraController = CameraController(
//       newCamera,
//       ResolutionPreset.medium,
//       enableAudio: false,
//     );
//
//     await _cameraController!.initialize();
//     _startFaceDetection();
//
//     setState(() {});
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final appProvider = Provider.of<AppProvider>(context, listen: true);
//     final isArabic = appProvider.locale?.languageCode == 'ar';
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: Directionality(
//           textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
//           child: Stack(
//             children: [
//               // Camera Preview with Face Detection
//               if (_isCameraInitialized)
//                 _buildCameraWithDetection()
//               else
//                 _buildLoadingState(),
//
//               // Header with Tab Toggle
//               Positioned(
//                 top: 20,
//                 left: 0,
//                 right: 0,
//                 child: _buildHeader(context),
//               ),
//
//               // Face Detection Info
//               if (_faces.isNotEmpty)
//                 Positioned(
//                   top: 100,
//                   left: 20,
//                   child: _buildFaceDetectionInfo(),
//                 ),
//
//               // Bottom Controls
//               Positioned(
//                 bottom: 30,
//                 left: 0,
//                 right: 0,
//                 child: _buildBottomControls(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCameraWithDetection() {
//     return Stack(
//       children: [
//         // Camera Preview
//         SizedBox(
//           width: double.infinity,
//           height: double.infinity,
//           child: CameraPreview(_cameraController!),
//         ),
//
//         // Gradient Overlay
//         Positioned.fill(
//           child: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.transparent,
//                   Colors.black.withValues(alpha: 0.3),
//                   Colors.black.withValues(alpha: 0.6),
//                 ],
//               ),
//             ),
//           ),
//         ),
//
//         // Face Detection Overlay
//         CustomPaint(painter: FaceDetectionPainter(_faces), size: Size.infinite),
//       ],
//     );
//   }
//
//   Widget _buildLoadingState() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(color: Colors.white),
//           SizedBox(height: 20),
//           Text(
//             'Initializing Camera...',
//             style: TextStyle(color: Colors.white, fontSize: 16),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     return Consumer<RatingProvider>(
//       builder: (context, provider, child) {
//         return Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: ColorRes.lightBlue,
//                 borderRadius: BorderRadius.circular(25), // More rounded corners
//                 boxShadow: [
//                   BoxShadow(
//                     color: ColorRes.primaryColor.withOpacity(0.15),
//                     blurRadius: 15,
//                     offset: const Offset(0, 4),
//                     spreadRadius: 1,
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   // Camera Tab
//                   _buildTabButton(
//                     context: context,
//                     title: context.l10n?.camera ?? "Camera",
//                     isActive: provider.isCameraSelected,
//                     onTap: () {
//                       provider.setMode('camera');
//                       if (provider.isMapSelected) {
//                         provider.flipController.toggleCard();
//                       }
//                     },
//                     backgroundColor: provider.getCameraTabBgColor(),
//                     textColor: provider.getCameraTabTextColor(),
//                   ),
//
//                   // Map Tab
//                   _buildTabButton(
//                     context: context,
//                     title: context.l10n?.map ?? "Map",
//                     isActive: provider.isMapSelected,
//                     onTap: () {
//                       provider.setMode('map');
//                       if (provider.isCameraSelected) {
//                         provider.flipController.toggleCard();
//                       }
//                     },
//                     backgroundColor: provider.getMapTabBgColor(),
//                     textColor: provider.getMapTabTextColor(),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // Reusable Tab Button Widget
//   Widget _buildTabButton({
//     required BuildContext context,
//     required String title,
//     required bool isActive,
//     required VoidCallback onTap,
//     required Color backgroundColor,
//     required Color textColor,
//   }) {
//     return Container(
//       width: 131,
//       height: 41,
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(20), // Smooth rounded corners
//         boxShadow:
//             isActive
//                 ? [
//                   BoxShadow(
//                     color: ColorRes.primaryColor.withOpacity(0.2),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ]
//                 : null,
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: onTap,
//           splashColor: ColorRes.primaryColor.withOpacity(0.1),
//           highlightColor: ColorRes.primaryColor.withOpacity(0.05),
//           child: Center(
//             child: Text(
//               title,
//               style: styleW500S14.copyWith(
//                 color: textColor,
//                 fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetectionStatus() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.6),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             _faces.isNotEmpty ? Icons.face : Icons.face_retouching_natural,
//             color: _faces.isNotEmpty ? Colors.green : Colors.orange,
//             size: 20,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             _faces.isNotEmpty
//                 ? '${_faces.length} face${_faces.length > 1 ? 's' : ''} detected'
//                 : 'No faces detected',
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFaceDetectionInfo() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.7),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Face Detection Active',
//             style: TextStyle(
//               color: Colors.green,
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             'Faces: ${_faces.length}',
//             style: const TextStyle(color: Colors.white, fontSize: 12),
//           ),
//           if (_faces.isNotEmpty) ...[
//             const SizedBox(height: 4),
//             ..._faces.asMap().entries.map((entry) {
//               final face = entry.value;
//               return Text(
//                 'Face ${entry.key + 1}: ${_getFaceEmotion(face)}',
//                 style: const TextStyle(color: Colors.white, fontSize: 10),
//               );
//             }),
//           ],
//         ],
//       ),
//     );
//   }
//
//   String _getFaceEmotion(Face face) {
//     final smileProb = face.smilingProbability ?? 0;
//     if (smileProb > 0.8) return '😊 Happy';
//     if (smileProb > 0.4) return '😐 Neutral';
//     return '😐';
//   }
//
//   Widget _buildBottomControls() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 30),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           // Flash/Torch Button
//           _buildControlButton(
//             icon: _isTorchOn ? Icons.flash_on : Icons.flash_off,
//             label: 'Flash',
//             onTap: _toggleTorch,
//           ),
//
//           // Capture Button
//           _buildCaptureButton(),
//
//           // Switch Camera Button
//           _buildControlButton(
//             icon: Icons.cameraswitch,
//             label: 'Switch',
//             onTap: _switchCamera,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildControlButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return Column(
//       children: [
//         Container(
//           width: 60,
//           height: 60,
//           decoration: BoxDecoration(
//             color: Colors.black.withOpacity(0.5),
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.white.withOpacity(0.3)),
//           ),
//           child: IconButton(
//             icon: Icon(icon, color: Colors.white),
//             onPressed: onTap,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
//       ],
//     );
//   }
//
//   Widget _buildCaptureButton() {
//     return Column(
//       children: [
//         Container(
//           width: 80,
//           height: 80,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             shape: BoxShape.circle,
//             border: Border.all(color: ColorRes.primaryColor, width: 4),
//           ),
//           child: IconButton(
//             icon: Icon(
//               Icons.camera_alt,
//               color: ColorRes.primaryColor,
//               size: 30,
//             ),
//             onPressed: () {
//               // Handle photo capture
//               _capturePhoto();
//             },
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           'Capture',
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 12,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Future<void> _capturePhoto() async {
//     try {
//       final image = await _cameraController!.takePicture();
//       // Handle the captured image
//       print('Photo captured: ${image.path}');
//
//       // Show success feedback
//     } catch (e) {
//       print('Error capturing photo: $e');
//     }
//   }
// }
//
// class FaceDetectionPainter extends CustomPainter {
//   final List<Face> faces;
//
//   FaceDetectionPainter(this.faces);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..color = Colors.green
//           ..strokeWidth = 3.0;
//
//     final landmarkPaint =
//         Paint()
//           ..style = PaintingStyle.fill
//           ..color = Colors.blue
//           ..strokeWidth = 2.0;
//
//     for (final face in faces) {
//       // Draw face bounding box
//       canvas.drawRect(face.boundingBox, paint);
//
//       // Draw facial landmarks
//       for (final landmark in face.landmarks.values) {
//         if (landmark != null) {
//           final point = landmark.position;
//           canvas.drawCircle(
//             Offset(point.x.toDouble(), point.y.toDouble()),
//             4,
//             landmarkPaint,
//           );
//         }
//       }
//
//       // Draw face info
//       _drawFaceInfo(canvas, face, size);
//     }
//   }
//
//   void _drawFaceInfo(Canvas canvas, Face face, Size size) {
//     final textPainter = TextPainter(textDirection: TextDirection.ltr);
//
//     final smileProb = face.smilingProbability ?? 0;
//     final text = '${(smileProb * 100).toStringAsFixed(0)}% Happy';
//
//     textPainter.text = TextSpan(
//       text: text,
//       style: const TextStyle(
//         color: Colors.white,
//         fontSize: 12,
//         fontWeight: FontWeight.bold,
//       ),
//     );
//
//     textPainter.layout();
//     textPainter.paint(
//       canvas,
//       Offset(face.boundingBox.left, face.boundingBox.top - 20),
//     );
//   }
//
//   @override
//   bool shouldRepaint(covariant FaceDetectionPainter oldDelegate) =>
//       oldDelegate.faces != faces;
// }
//
// // class FaceDetectionScreen extends StatefulWidget {
// //   const FaceDetectionScreen({super.key});
// //
// //   @override
// //   State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
// // }
// //
// // class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
// //   CameraController? _cameraController;
// //   List<CameraDescription>? cameras;
// //   bool _isDetecting = false;
// //
// //   late FaceDetector _faceDetector;
// //   List<Face> _faces = [];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _initializeCamera();
// //     _faceDetector = FaceDetector(
// //       options: FaceDetectorOptions(
// //         enableContours: true,
// //         enableClassification: true,
// //         performanceMode: FaceDetectorMode.fast,
// //       ),
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     _cameraController?.dispose();
// //     _faceDetector.close();
// //     super.dispose();
// //   }
// //
// //   Future<void> _initializeCamera() async {
// //     cameras = await availableCameras();
// //     final front = cameras!.firstWhere(
// //       (camera) => camera.lensDirection == CameraLensDirection.front,
// //     );
// //
// //     _cameraController = CameraController(
// //       front,
// //       ResolutionPreset.medium,
// //       enableAudio: false,
// //     );
// //
// //     await _cameraController!.initialize();
// //
// //     _cameraController!.startImageStream((image) async {
// //       if (_isDetecting) return;
// //       _isDetecting = true;
// //
// //       final inputImage = InputImage.fromBytes(
// //         bytes: image.planes[0].bytes,
// //         metadata: InputImageMetadata(
// //           size: Size(image.width.toDouble(), image.height.toDouble()),
// //           rotation: InputImageRotation.rotation0deg,
// //           format: InputImageFormat.yuv420,
// //           bytesPerRow: image.planes.first.bytesPerRow,
// //         ),
// //       );
// //
// //       final faces = await _faceDetector.processImage(inputImage);
// //
// //       if (mounted) {
// //         setState(() {
// //           _faces = faces;
// //         });
// //       }
// //
// //       _isDetecting = false;
// //     });
// //
// //     setState(() {});
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (_cameraController == null || !_cameraController!.value.isInitialized) {
// //       return const Center(child: CircularProgressIndicator());
// //     }
// //
// //     return Stack(
// //       children: [
// //         Stack(
// //           alignment: AlignmentGeometry.directional(0.0, 0.0),
// //
// //           children: [
// //             Expanded(child: CameraPreview(_cameraController!)),
// //
// //             // Gradient Overlay
// //             Positioned.fill(
// //               child: Container(
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(
// //                     begin: Alignment.topCenter,
// //                     end: Alignment.bottomCenter,
// //                     colors: [
// //                       Colors.transparent,
// //                       Colors.black.withValues(alpha: 0.3),
// //                       Colors.black.withValues(alpha: 0.7),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ),
// //
// //             // Main Content
// //             Positioned.fill(
// //               child: Column(
// //                 children: [
// //                   // Top spacing
// //                   const SizedBox(height: 40),
// //
// //                   ///Camera and Map Flip Button Toggle
// //                   Consumer<RatingProvider>(
// //                     builder: (context, provider, child) {
// //                       return Row(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children: [
// //                           Container(
// //                             decoration: BoxDecoration(
// //                               color: ColorRes.lightBlue,
// //                               borderRadius: BorderRadius.circular(25),
// //                               border: Border.all(color: ColorRes.lightBlue),
// //                             ),
// //                             child: Row(
// //                               children: [
// //                                 // Camera Tab
// //                                 SizedBox(
// //                                   width: 131,
// //                                   height: 41,
// //                                   child: SubmitButton(
// //                                     title: context.l10n?.camera ?? "Camera",
// //                                     onTap: provider.showCamera /*() {
// //                                     provider.setMode('camera');
// //
// //                                     if (provider.isMapSelected) {
// //                                       provider.flipController.toggleCard();
// //                                     }
// //                                   }*/,
// //                                     style: styleW500S14.copyWith(
// //                                       color: provider.getCameraTabTextColor(),
// //                                     ),
// //                                     bgColor: provider.getCameraTabBgColor(),
// //                                     raduis: 10,
// //                                   ),
// //                                 ),
// //                                 // Map Tab
// //                                 SizedBox(
// //                                   width: 131,
// //                                   height: 41,
// //                                   child: SubmitButton(
// //                                     raduis: 10,
// //                                     title: context.l10n?.map ?? "Map",
// //                                     style: styleW500S14.copyWith(
// //                                       color: provider.getMapTabTextColor(),
// //                                     ),
// //                                     onTap: provider.showMap /*() {
// //                                     provider.setMode('map');
// //                                     if (provider.isCameraSelected) {
// //                                       provider.flipController.toggleCard();
// //                                     }
// //                                   }*/,
// //                                     bgColor: provider.getMapTabBgColor(),
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ],
// //                       );
// //                     },
// //                   ),
// //
// //                   // Spacer to push content to bottom
// //                   const Spacer(),
// //
// //                   /// Profile Info Section
// //                   Padding(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 20,
// //                       vertical: 10,
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         /// Name and Action Buttons Row
// //                         // Row(
// //                         //   children: [
// //                         //     // Profile Info
// //                         //     Expanded(
// //                         //       flex: 2,
// //                         //       child: InkWell(
// //                         //         onTap: () {
// //                         //           print("rate---------------- 1");
// //                         //           openCustomDialog(
// //                         //             context,
// //                         //             borderRadius: 30,
// //                         //             title:
// //                         //                 context.l10n?.sendRating ?? "Send Rating",
// //                         //             customChild: StarRatingWidget(
// //                         //               rating:
// //                         //                   provider
// //                         //                       .selectedUser
// //                         //                       ?.profile
// //                         //                       ?.ratingsAvg ??
// //                         //                   0.0,
// //                         //               activeColor: ColorRes.primaryColor,
// //                         //               inactiveColor: ColorRes.primaryColor,
// //                         //               size: 37,
// //                         //             ),
// //                         //             confirmBtnTitle: context.l10n?.send ?? "Send",
// //                         //           );
// //                         //         },
// //                         //         child: Container(
// //                         //           decoration: BoxDecoration(
// //                         //             color: ColorRes.primaryColor.withValues(
// //                         //               alpha: 0.1,
// //                         //             ),
// //                         //             borderRadius: BorderRadius.circular(15),
// //                         //           ),
// //                         //           padding: const EdgeInsets.symmetric(
// //                         //             horizontal: 15,
// //                         //             vertical: 15,
// //                         //           ),
// //                         //           child: Column(
// //                         //             crossAxisAlignment: CrossAxisAlignment.start,
// //                         //             children: [
// //                         //               Text(
// //                         //                 isArabic!
// //                         //                     ? "كادين شلايفر"
// //                         //                     : "Kadin Schleifer",
// //                         //                 overflow: TextOverflow.ellipsis,
// //                         //                 maxLines: 2,
// //                         //                 style: styleW700S20.copyWith(
// //                         //                   color: ColorRes.white,
// //                         //                 ),
// //                         //               ),
// //                         //               const SizedBox(height: 9),
// //                         //               // Rating Section
// //                         //               Row(
// //                         //                 mainAxisAlignment:
// //                         //                     MainAxisAlignment.start,
// //                         //                 children: [
// //                         //                   Text(
// //                         //                     "(8.84/10)",
// //                         //                     style: styleW700S12.copyWith(
// //                         //                       color: ColorRes.white,
// //                         //                     ),
// //                         //                   ),
// //                         //                   6.pw.spaceHorizontal,
// //                         //                   StarRatingWidget(
// //                         //                     rating: 4.5,
// //                         //                     size: 10,
// //                         //                     space: 8,
// //                         //                     activeColor: ColorRes.yellowColor,
// //                         //                     inactiveColor: ColorRes.yellowColor,
// //                         //                   ),
// //                         //                   6.pw.spaceHorizontal,
// //                         //                   Text(
// //                         //                     "00",
// //                         //                     style: styleW700S12.copyWith(
// //                         //                       color: ColorRes.white,
// //                         //                     ),
// //                         //                   ),
// //                         //                 ],
// //                         //               ),
// //                         //               const SizedBox(height: 10),
// //                         //               // Rate Button
// //                         //               SizedBox(
// //                         //                 width: 80,
// //                         //                 child: SubmitButton(
// //                         //                   title: context.l10n?.rate ?? "Rate",
// //                         //                   height: 28,
// //                         //                   style: styleW500S12.copyWith(
// //                         //                     color: ColorRes.white,
// //                         //                   ),
// //                         //                 ),
// //                         //               ),
// //                         //             ],
// //                         //           ),
// //                         //         ),
// //                         //       ),
// //                         //     ),
// //                         //
// //                         //     15.pw.spaceHorizontal,
// //                         //
// //                         //     // Action Buttons
// //                         //     Expanded(
// //                         //       flex: 1,
// //                         //       child: Column(
// //                         //         children: [
// //                         //           SizedBox(
// //                         //             width: 120,
// //                         //             child: SubmitButton2(
// //                         //               raduis: 15,
// //                         //               height: 45,
// //                         //               title:
// //                         //                   context.l10n?.profileVisit ??
// //                         //                   "Visit Profile",
// //                         //               onTap: () {
// //                         //                 print("Visit Profile");
// //                         //               },
// //                         //               icon: AssetRes.userIcon2,
// //                         //             ),
// //                         //           ),
// //                         //           const SizedBox(height: 10),
// //                         //           SizedBox(
// //                         //             width: 120,
// //                         //             child: SubmitButton2(
// //                         //               height: 45,
// //                         //               raduis: 15,
// //                         //               title:
// //                         //                   context.l10n?.privateChat ??
// //                         //                   "Private Chat",
// //                         //               onTap: () {},
// //                         //               icon: AssetRes.msgIcon,
// //                         //             ),
// //                         //           ),
// //                         //         ],
// //                         //       ),
// //                         //     ),
// //                         //   ],
// //                         // ),
// //                         const SizedBox(height: 40),
// //
// //                         // Bottom Control Buttons
// //                         Consumer<RatingProvider>(
// //                           builder: (context, provider, child) {
// //                             return Row(
// //                               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //                               children: [
// //                                 ///Torch light
// //                                 // buildTorchToggleButton(),
// //                                 InkWell(
// //                                   borderRadius: BorderRadius.circular(50.pw),
// //                                   onTap: () {
// //                                     if (provider.isTorchAvailable) {
// //                                       provider.toggleTorch();
// //                                     } else {
// //                                       showCustomToast(
// //                                         "Flashlight not available on this device",
// //                                       );
// //                                     }
// //                                   },
// //                                   child: Container(
// //                                     width: 60,
// //                                     height: 60,
// //                                     decoration: BoxDecoration(
// //                                       color: Colors.black.withValues(
// //                                         alpha: 0.4,
// //                                       ),
// //                                       shape: BoxShape.circle,
// //                                       border: Border.all(
// //                                         color: Colors.white.withValues(
// //                                           alpha: 0.4,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     child: const Padding(
// //                                       padding: EdgeInsets.all(19),
// //                                       child: SvgAsset(
// //                                         imagePath: AssetRes.flashIcon,
// //                                         width: 19,
// //                                         height: 19,
// //                                       ),
// //                                     ),
// //                                   ),
// //                                 ),
// //
// //                                 // Camera Button
// //                                 Consumer<RatingProvider>(
// //                                   builder: (context, provider, child) {
// //                                     return InkWell(
// //                                       onTap: () async {
// //                                         await checkCameraPermission(context);
// //                                         if (context.mounted) {
// //                                           provider.openCamera(context);
// //                                         }
// //                                       },
// //                                       borderRadius: BorderRadius.circular(80),
// //                                       child: Container(
// //                                         width: 80,
// //                                         height: 80,
// //                                         decoration: BoxDecoration(
// //                                           color: Colors.white,
// //                                           shape: BoxShape.circle,
// //                                           border: Border.all(
// //                                             color: ColorRes.primaryColor,
// //                                             width: 4,
// //                                           ),
// //                                         ),
// //                                         child: const Icon(
// //                                           Icons.camera_alt,
// //                                           color: ColorRes.primaryColor,
// //                                           size: 30,
// //                                         ),
// //                                       ),
// //                                     );
// //                                   },
// //                                 ),
// //
// //                                 // Gallery Button
// //                                 Consumer<RatingProvider>(
// //                                   builder: (context, provider, child) {
// //                                     return InkWell(
// //                                       onTap: () {
// //                                         provider.openGallery(context);
// //                                       },
// //                                       child: Container(
// //                                         width: 60,
// //                                         height: 60,
// //                                         decoration: BoxDecoration(
// //                                           color: Colors.black.withValues(
// //                                             alpha: 0.5,
// //                                           ),
// //                                           shape: BoxShape.circle,
// //                                           border: Border.all(
// //                                             color: Colors.white.withValues(
// //                                               alpha: 0.3,
// //                                             ),
// //                                           ),
// //                                         ),
// //                                         child: const Padding(
// //                                           padding: EdgeInsets.all(19),
// //                                           child: SvgAsset(
// //                                             imagePath: AssetRes.cameraIcon3,
// //                                             width: 19,
// //                                             height: 19,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     );
// //                                   },
// //                                 ),
// //                               ],
// //                             );
// //                           },
// //                         ),
// //                         90.ph.spaceVertical,
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //         CustomPaint(painter: FacePainter(_faces)),
// //       ],
// //     );
// //   }
// // }
// //
// // class FacePainter extends CustomPainter {
// //   final List<Face> faces;
// //
// //   FacePainter(this.faces);
// //
// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final paint =
// //         Paint()
// //           ..style = PaintingStyle.stroke
// //           ..color = Colors.green
// //           ..strokeWidth = 2.0;
// //
// //     for (final face in faces) {
// //       canvas.drawRect(face.boundingBox, paint);
// //     }
// //   }
// //
// //   @override
// //   bool shouldRepaint(covariant FacePainter oldDelegate) =>
// //       oldDelegate.faces != faces;
// // }
