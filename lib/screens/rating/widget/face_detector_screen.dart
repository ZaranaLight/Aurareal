// import 'package:aura_real/aura_real.dart';
// import 'package:camera/camera.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
//
// class FaceDetectionScreen extends StatefulWidget {
//   const FaceDetectionScreen({super.key});
//
//   @override
//   _FaceDetectionScreenState createState() => _FaceDetectionScreenState();
// }
//
// class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
//   CameraController? _cameraController;
//   bool _isDetecting = false;
//   FaceDetector? _faceDetector;
//   List<Face> _faces = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _faceDetector = FaceDetector(
//       options: FaceDetectorOptions(
//         enableContours: true,
//         enableClassification: true,
//         enableLandmarks: true,
//       ),
//     );
//     _initializeCamera();
//   }
//
//   List<CameraDescription> cameras = [];
//
//   Future<void> _initializeCamera() async {
//     if (cameras.isEmpty) return;
//
//     _cameraController = CameraController(
//       cameras.first,
//       ResolutionPreset.medium,
//       enableAudio: false,
//     );
//
//     await _cameraController!.initialize();
//
//     _cameraController!.startImageStream((CameraImage image) async {
//       if (_isDetecting) return;
//       _isDetecting = true;
//
//       try {
//         final allBytes = WriteBuffer();
//         for (var plane in image.planes) {
//           allBytes.putUint8List(plane.bytes);
//         }
//         final bytes = allBytes.done().buffer.asUint8List();
//
//         final inputImage = InputImage.fromBytes(
//           bytes: bytes,
//           metadata: InputImageMetadata(
//             size: Size(image.width.toDouble(), image.height.toDouble()),
//             rotation: InputImageRotation.rotation0deg,
//             format: InputImageFormat.nv21,
//             bytesPerRow:
//                 image.planes.first.bytesPerRow, // only one value is required
//           ),
//         );
//
//         final faces = await _faceDetector!.processImage(inputImage);
//
//         if (mounted) {
//           setState(() {
//             _faces = faces;
//           });
//         }
//       } catch (e) {
//         print('Face detection error: $e');
//       } finally {
//         _isDetecting = false;
//       }
//     });
//
//     setState(() {});
//   }
//
//   @override
//   void dispose() {
//     _cameraController?.dispose();
//     _faceDetector?.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_cameraController == null || !_cameraController!.value.isInitialized) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }
//
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           CameraPreview(_cameraController!),
//           CustomPaint(painter: FacePainter(_faces)),
//         ],
//       ),
//     );
//   }
// }
//
// class FacePainter extends CustomPainter {
//   final List<Face> faces;
//
//   FacePainter(this.faces);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..color = Colors.red
//           ..strokeWidth = 3.0;
//
//     for (var face in faces) {
//       canvas.drawRect(face.boundingBox, paint);
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }
