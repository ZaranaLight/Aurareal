import 'package:aura_real/aura_real.dart';
import 'package:aura_real/screens/rating/widget/face_detector_screen.dart';
import 'package:aura_real/screens/rating/widget/user_profile_rating_widget.dart';
import 'package:flip_card/flip_card.dart';

class RatingScreen extends StatelessWidget {
  const RatingScreen({super.key});

  static const routeName = "rating_screen";

  // This is the correct way to provide the RatingProvider
  static Widget builder(BuildContext context) {
    return ChangeNotifierProvider<RatingProvider>(
      create: (context) => RatingProvider(),
      child: _RatingScreenContent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If navigated directly without provider, wrap with provider
    return ChangeNotifierProvider<RatingProvider>(
      create: (context) => RatingProvider(),
      child: _RatingScreenContent(),
    );
  }
}

// Separate content widget that consumes the provider
class _RatingScreenContent extends StatefulWidget {
  _RatingScreenContent();

  @override
  State<_RatingScreenContent> createState() => _RatingScreenContentState();
}

class _RatingScreenContentState extends State<_RatingScreenContent> {
  // late FaceCameraController controller;
  // late FaceCameraController _faceCameraController;
  //
  // @override
  // void initState() {
  //   _faceCameraController = FaceCameraController(
  //     autoCapture: true,
  //     defaultCameraLens: CameraLens.front,
  //     onCapture: (File? image) {
  //       print("image --->  ${image}");
  //     },
  //   );
  //   super.initState();
  // }
  //
  // var newRateVal;
  //
  // ///
  //
  // final FaceDetector _faceDetector = FaceDetector(
  //   options: FaceDetectorOptions(
  //     enableContours: true,
  //     enableClassification: true,
  //   ),
  // );
  //
  // List<Face> detectedFaces = [];
  //

  @override
  void dispose() {
    // _faceCameraController.dispose();
    // _faceDetector.close();
    super.dispose();
  }

  ///
  /// ML Kit Face Detection
  /// Convert frame to InputImage for ML Kit
  // void _processCameraFrame(
  //     Uint8List bytes,
  //     Size size,
  //     InputImageRotation rotation,
  //     InputImageFormat format,
  //     ) async {
  //   final inputImage = InputImage.fromBytes(
  //     bytes: bytes,
  //     metadata: InputImageMetadata(
  //       size: size,
  //       rotation: rotation,
  //       format: format,
  //       bytesPerRow: size.width.toInt() * 4, // approximate, adjust if needed
  //     ),
  //   );
  //
  //   final faces = await _faceDetector.processImage(inputImage);
  //
  //   if (mounted) {
  //     setState(() {
  //       detectedFaces = faces;
  //     });
  //   }
  // }
  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: true);
    final isArabic = appProvider.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Consumer<RatingProvider>(
            builder: (context, provider, child) {
              return FlipCard(
                direction: FlipDirection.HORIZONTAL,
                flipOnTouch: false,
                controller: provider.flipController,
                front: _buildCameraView(context, provider, isArabic),
                // front: FaceDetectionScreen(),
                back: _buildMapView(context, provider),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCameraView(
    BuildContext context,
    RatingProvider provider,
    bool? isArabic,
  ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: SvgAsset(imagePath: AssetRes.ratingImg, fit: BoxFit.cover),
          ),

          Positioned.fill(
            child:
                provider.capturedImage != null
                    ? Image.file(provider.capturedImage!, fit: BoxFit.cover)
                    : SvgAsset(
                      imagePath: AssetRes.ratingImg,
                      fit: BoxFit.cover,
                    ),
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          Positioned.fill(
            child: Column(
              children: [
                // Top spacing
                const SizedBox(height: 40),

                ///Camera and Map Flip Button Toggle
                Consumer<RatingProvider>(
                  builder: (context, provider, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: ColorRes.lightBlue,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: ColorRes.lightBlue),
                          ),
                          child: Row(
                            children: [
                              // Camera Tab
                              SizedBox(
                                width: 131,
                                height: 41,
                                child: SubmitButton(
                                  title: context.l10n?.camera ?? "Camera",
                                  onTap: provider.showCamera /*() {
                                    provider.setMode('camera');

                                    if (provider.isMapSelected) {
                                      provider.flipController.toggleCard();
                                    }
                                  }*/,
                                  style: styleW500S14.copyWith(
                                    color: provider.getCameraTabTextColor(),
                                  ),
                                  bgColor: provider.getCameraTabBgColor(),
                                  raduis: 10,
                                ),
                              ),
                              // Map Tab
                              SizedBox(
                                width: 131,
                                height: 41,
                                child: SubmitButton(
                                  raduis: 10,
                                  title: context.l10n?.map ?? "Map",
                                  style: styleW500S14.copyWith(
                                    color: provider.getMapTabTextColor(),
                                  ),
                                  onTap: provider.showMap /*() {
                                    provider.setMode('map');
                                    if (provider.isCameraSelected) {
                                      provider.flipController.toggleCard();
                                    }
                                  }*/,
                                  bgColor: provider.getMapTabBgColor(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                // Spacer to push content to bottom
                const Spacer(),

                /// Profile Info Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      /// Name and Action Buttons Row
                      // Row(
                      //   children: [
                      //     // Profile Info
                      //     Expanded(
                      //       flex: 2,
                      //       child: InkWell(
                      //         onTap: () {
                      //           print("rate---------------- 1");
                      //           openCustomDialog(
                      //             context,
                      //             borderRadius: 30,
                      //             title:
                      //                 context.l10n?.sendRating ?? "Send Rating",
                      //             customChild: StarRatingWidget(
                      //               rating:
                      //                   provider
                      //                       .selectedUser
                      //                       ?.profile
                      //                       ?.ratingsAvg ??
                      //                   0.0,
                      //               activeColor: ColorRes.primaryColor,
                      //               inactiveColor: ColorRes.primaryColor,
                      //               size: 37,
                      //             ),
                      //             confirmBtnTitle: context.l10n?.send ?? "Send",
                      //           );
                      //         },
                      //         child: Container(
                      //           decoration: BoxDecoration(
                      //             color: ColorRes.primaryColor.withValues(
                      //               alpha: 0.1,
                      //             ),
                      //             borderRadius: BorderRadius.circular(15),
                      //           ),
                      //           padding: const EdgeInsets.symmetric(
                      //             horizontal: 15,
                      //             vertical: 15,
                      //           ),
                      //           child: Column(
                      //             crossAxisAlignment: CrossAxisAlignment.start,
                      //             children: [
                      //               Text(
                      //                 isArabic!
                      //                     ? "كادين شلايفر"
                      //                     : "Kadin Schleifer",
                      //                 overflow: TextOverflow.ellipsis,
                      //                 maxLines: 2,
                      //                 style: styleW700S20.copyWith(
                      //                   color: ColorRes.white,
                      //                 ),
                      //               ),
                      //               const SizedBox(height: 9),
                      //               // Rating Section
                      //               Row(
                      //                 mainAxisAlignment:
                      //                     MainAxisAlignment.start,
                      //                 children: [
                      //                   Text(
                      //                     "(8.84/10)",
                      //                     style: styleW700S12.copyWith(
                      //                       color: ColorRes.white,
                      //                     ),
                      //                   ),
                      //                   6.pw.spaceHorizontal,
                      //                   StarRatingWidget(
                      //                     rating: 4.5,
                      //                     size: 10,
                      //                     space: 8,
                      //                     activeColor: ColorRes.yellowColor,
                      //                     inactiveColor: ColorRes.yellowColor,
                      //                   ),
                      //                   6.pw.spaceHorizontal,
                      //                   Text(
                      //                     "00",
                      //                     style: styleW700S12.copyWith(
                      //                       color: ColorRes.white,
                      //                     ),
                      //                   ),
                      //                 ],
                      //               ),
                      //               const SizedBox(height: 10),
                      //               // Rate Button
                      //               SizedBox(
                      //                 width: 80,
                      //                 child: SubmitButton(
                      //                   title: context.l10n?.rate ?? "Rate",
                      //                   height: 28,
                      //                   style: styleW500S12.copyWith(
                      //                     color: ColorRes.white,
                      //                   ),
                      //                 ),
                      //               ),
                      //             ],
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //
                      //     15.pw.spaceHorizontal,
                      //
                      //     // Action Buttons
                      //     Expanded(
                      //       flex: 1,
                      //       child: Column(
                      //         children: [
                      //           SizedBox(
                      //             width: 120,
                      //             child: SubmitButton2(
                      //               raduis: 15,
                      //               height: 45,
                      //               title:
                      //                   context.l10n?.profileVisit ??
                      //                   "Visit Profile",
                      //               onTap: () {
                      //                 print("Visit Profile");
                      //               },
                      //               icon: AssetRes.userIcon2,
                      //             ),
                      //           ),
                      //           const SizedBox(height: 10),
                      //           SizedBox(
                      //             width: 120,
                      //             child: SubmitButton2(
                      //               height: 45,
                      //               raduis: 15,
                      //               title:
                      //                   context.l10n?.privateChat ??
                      //                   "Private Chat",
                      //               onTap: () {},
                      //               icon: AssetRes.msgIcon,
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      const SizedBox(height: 40),

                      // Bottom Control Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ///Torch light
                          // buildTorchToggleButton(),
                          InkWell(
                            borderRadius: BorderRadius.circular(50.pw),
                            onTap: () {
                              if (provider.isTorchAvailable) {
                                provider.toggleTorch();
                              } else {
                                showCustomToast(
                                  "Flashlight not available on this device",
                                );
                              }
                            },
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.4),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.4),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(19),
                                child: SvgAsset(
                                  imagePath: AssetRes.flashIcon,
                                  width: 19,
                                  height: 19,
                                ),
                              ),
                            ),
                          ),

                          // Camera Button
                          Consumer<RatingProvider>(
                            builder: (context, provider, child) {
                              return InkWell(
                                onTap: () async {
                                  await checkCameraPermission(context);
                                  if (context.mounted) {
                                    provider.openCamera(context);
                                  }
                                },
                                borderRadius: BorderRadius.circular(80),
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ColorRes.primaryColor,
                                      width: 4,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: ColorRes.primaryColor,
                                    size: 30,
                                  ),
                                ),
                              );
                            },
                          ),

                          // Gallery Button
                          Consumer<RatingProvider>(
                            builder: (context, provider, child) {
                              return InkWell(
                                onTap: () {
                                  provider.openGallery(context);
                                },
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(19),
                                    child: SvgAsset(
                                      imagePath: AssetRes.cameraIcon3,
                                      width: 19,
                                      height: 19,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      90.ph.spaceVertical,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Add this widget to your camera UI
  Widget buildTorchToggleButton() {
    return Consumer<RatingProvider>(
      builder: (context, provider, child) {
        if (!provider.isCameraSelected || !provider.isTorchAvailable) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: provider.toggleTorch,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color:
                  provider.isTorchOn
                      ? ColorRes.primaryColor
                      : ColorRes.primaryColor.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: ColorRes.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(
              provider.isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: ColorRes.white,
              size: 24,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapView(BuildContext context, RatingProvider provider) {
    var latitude = PrefService.getDouble(PrefKeys.latitude);
    var longitude = PrefService.getDouble(PrefKeys.longitude);

    return StackedLoader(
      loading: provider.loader,
      child: FutureBuilder<LatLng?>(
        future: provider.getCurrentLocation(),
        builder: (context, snapshot) {
          LatLng initialPosition = LatLng(
            latitude,
            longitude,
          ); // Fallback: San Francisco
          Set<Circle> circles = {};

          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData &&
              snapshot.data != null) {
            initialPosition = snapshot.data!;
            circles.add(
              Circle(
                circleId: const CircleId('user_location'),
                center: initialPosition,
                radius: 16093.4,
                // 10 miles in meters
                fillColor: Colors.blue.withValues(alpha: 0.2),
                strokeColor: ColorRes.primaryColor.withValues(alpha: 0.3),
                strokeWidth: 1,
              ),
            );
          }

          return StackedLoader(
            loading: provider.loader,
            child: Container(
              color: Colors.white,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: initialPosition,
                      zoom: 12,
                    ),
                    markers: provider.markers,
                    circles: circles,
                    onMapCreated: provider.onMapCreated,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    buildingsEnabled: true,
                    indoorViewEnabled: true,
                    trafficEnabled: false,
                    mapType: MapType.normal,
                    style: '''
                [
                  {
                    "elementType": "geometry",
                    "stylers": [
                      {
                        "color": "#f5f5f5"
                      }
                    ]
                  },
                  {
                    "elementType": "labels.icon",
                    "stylers": [
                      {
                        "visibility": "off"
                      }
                    ]
                  },
                  {
                    "elementType": "labels.text.fill",
                    "stylers": [
                      {
                        "color": "#616161"
                      }
                    ]
                  },
                  {
                    "elementType": "labels.text.stroke",
                    "stylers": [
                      {
                        "color": "#f5f5f5"
                      }
                    ]
                  },
                  {
                    "featureType": "water",
                    "elementType": "geometry",
                    "stylers": [
                      {
                        "color": "#c9c9c9"
                      }
                    ]
                  }
                ]
                ''',
                  ),

                  ///People Are Loaded
                  Positioned(
                    left: Constants.horizontalPadding,
                    top: 8.ph,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: ColorRes.white,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 15.pw,
                        vertical: 10.ph,
                      ),
                      child: Text(
                        "${provider.users.length.toString()} people are loaded",
                        style: styleW400S12.copyWith(
                          color: ColorRes.primaryColor,
                        ),
                      ),
                    ),
                  ),

                  ///Camera and Map
                  Positioned(
                    top: 50,
                    left: 0,
                    right: 0,
                    child: Consumer<RatingProvider>(
                      builder: (context, provider, child) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: ColorRes.lightBlue,
                                borderRadius: BorderRadius.circular(8),
                                // border: Border.all(
                                //   color: ColorRes.transparent,
                                //   width: 2,
                                // ),
                                boxShadow: [
                                  BoxShadow(
                                    color: ColorRes.primaryColor.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 131,
                                    height: 41,
                                    child: SubmitButton(
                                      title: context.l10n?.camera ?? "Camera",
                                      onTap: () {
                                        provider.setMode('camera');
                                        provider.flipController.toggleCard();
                                      },
                                      style: styleW500S14.copyWith(
                                        color: provider.getCameraTabTextColor(),
                                      ),
                                      bgColor: provider.getCameraTabBgColor(),
                                      raduis: 10,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 131,
                                    height: 41,
                                    child: SubmitButton(
                                      raduis: 10,
                                      title: context.l10n?.map ?? "Map",
                                      style: styleW500S14.copyWith(
                                        color: provider.getMapTabTextColor(),
                                      ),
                                      onTap: () {
                                        provider.setMode('map');
                                      },
                                      bgColor: provider.getMapTabBgColor(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  ///Floating button
                  Positioned(
                    left: Constants.horizontalPadding,
                    top: 100,
                    child: Column(
                      children: [
                        FloatingActionButton(
                          heroTag: "1",
                          mini: true,
                          backgroundColor: Colors.white,
                          onPressed: () async {
                            final location =
                                await provider.getCurrentLocation();
                            if (location != null) {
                              provider.mapController?.animateCamera(
                                CameraUpdate.newLatLng(location),
                              );
                            }
                          },
                          child: const Icon(
                            Icons.my_location,
                            color: ColorRes.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton(
                          heroTag: "2",

                          mini: true,
                          backgroundColor: Colors.white,
                          onPressed: () {
                            provider.mapController?.animateCamera(
                              CameraUpdate.zoomIn(),
                            );
                          },
                          child: const Icon(
                            Icons.add,
                            color: ColorRes.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton(
                          heroTag: "3",

                          mini: true,
                          backgroundColor: Colors.white,
                          onPressed: () {
                            provider.mapController?.animateCamera(
                              CameraUpdate.zoomOut(),
                            );
                          },
                          child: const Icon(
                            Icons.remove,
                            color: ColorRes.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ///Profile Rating
                  if (provider.selectedUser != null)
                    Positioned(
                      bottom: 80,
                      left: 0,
                      right: 0,
                      child: UserProfileRatingWidget(
                        user: provider.selectedUser,
                        onPrivateChat: () {
                          print("On Private Chat");

                          provider.createChatRoom(context);
                        },
                        onVisitProfile: () {
                          print(
                            "Selected User ------- ${provider.selectedUser?.fullName}",
                          );
                          context.navigator.pushNamed(
                            UploadScreen.routeName,
                            arguments: provider.selectedUser?.id,
                          );

                          print("On Visit Profile");
                        },
                        onRate: () async {
                          final selectedRating = await showRatingDialog(
                            context,
                            isProfile: true,
                            provider.selectedUser?.profile?.ratingsAvg ?? 0.0,
                            onSubmit: () {},
                          );

                          if (provider.selectedUser == null) return;

                          final user = provider.selectedUser!;

                          print("user.isRated=== ${user.isRated}");

                          print("selectedRating=== ${selectedRating}");
                          if (!user.isRated!) {
                            await provider.newProfileRateAPI(
                              context,
                              raterId: user.id,
                              rating: selectedRating.toString(),
                            );
                          } else {
                            await provider.updateProfileRateAPI(
                              context,
                              raterId: user.id,
                              rating: selectedRating.toString(),
                            );
                          }

                          provider.notifyListeners();
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
