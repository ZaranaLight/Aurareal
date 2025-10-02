import 'package:aura_real/aura_real.dart';

class ProfileProvider extends ChangeNotifier {
  TextEditingController fullNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController websiteController = TextEditingController();
  TextEditingController bioController = TextEditingController();

  bool loader = false;
  bool createUserLoader = false;
  Profile? profileData;
  File? selectedImage; // Added for image selection

  /// Error messages
  String fullNameError = "";
  String emailError = "";
  String mobileError = "";
  String websiteError = "";
  String bioError = "";

  bool get isFormValid {
    return fullNameError.isEmpty &&
        emailError.isEmpty &&
        mobileError.isEmpty &&
        bioError.isEmpty &&
        websiteError.isEmpty &&
        fullNameController.text.trim().isNotEmpty &&
        emailController.text.trim().isNotEmpty &&
        mobileController.text.trim().isNotEmpty;
    websiteController.text.trim().isNotEmpty &&
        bioController.text.trim().isNotEmpty;
  }

  void onFullNameChanged(String value) {
    validate();
  }

  void onEmailChanged(String value) {
    validate();
  }

  ///On Mobile Changed
  void onMobileChanged(String value) {
    validate();
  }

  ///On Website Changed
  void onWebsiteChanged(String value) {
    validate();
  }

  ///On Bio Changed
  void onBioChanged(String value) {
    // validate();
  }

  /// Handle image selection
  Future<void> pickImage(BuildContext context) async {
    try {
      final File? imageFile = await openMediaPicker(
        context,
        mediaType: "profile",
      );

      if (imageFile != null) {
        selectedImage = imageFile;
        notifyListeners();
        print("✅ Image selected: ${selectedImage!.path}");
      }
    } catch (e) {
      print("❌ Error selecting image: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error selecting image: $e")));
    }
  }

  /// Clear selected image
  void clearSelectedImage() {
    selectedImage = null;
    notifyListeners();
  }

  /// Get current profile image URL or selected image
  String? get currentImageUrl {
    if (selectedImage != null) {
      return selectedImage!.path; // Local file path
    }
    return profileData?.profileImage != null &&
            profileData!.profileImage!.isNotEmpty
        ? "${EndPoints.domain}${profileData!.profileImage}"
        : null;
  }

  /// Check if user has selected a new image
  bool get hasNewImage => selectedImage != null;

  /// Validate inputs
  bool validate() {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final mobile = mobileController.text.trim();
    final website = websiteController.text.trim();
    final bio = bioController.text.trim();

    // Full name validation
    if (fullName.isEmpty) {
      fullNameError =
          navigatorKey.currentState?.context.l10n?.fullNameIsRequired ??
          "Full name is required";
    } else {
      fullNameError = "";
    }

    // Email validation
    if (email.isEmpty) {
      emailError =
          navigatorKey.currentState?.context.l10n?.emailIsRequired ??
          "Email is required";
    } else if (!email.isEmailValid()) {
      emailError =
          navigatorKey.currentState?.context.l10n?.invalidEmail ??
          "Enter a valid email address";
    } else if (email.hasSpaces()) {
      emailError =
          navigatorKey.currentState?.context.l10n?.emailShouldNotContainSpace ??
          "Email should not contain spaces";
    } else {
      emailError = "";
    }

    // Mobile validation
    if (mobile.isEmpty) {
      mobileError =
          navigatorKey.currentState?.context.l10n?.mobileIsRequired ??
          "Mobile number is required";
    } else if (!mobile.isPhoneValid()) {
      mobileError =
          navigatorKey.currentState?.context.l10n?.invalidMobile ??
          "Enter a valid mobile number";
    } else {
      mobileError = "";
    }

    // Website
    if (website.isNotEmpty && !website.isWebsiteValid()) {
      websiteError =
          navigatorKey.currentState?.context.l10n?.invalidWebsite ??
          "Enter a valid website";
    } else {
      websiteError = "";
    }
    //
    // // Bio validation
    // if (bio.isEmpty) {
    //   bioError =
    //       navigatorKey.currentState?.context.l10n?.bioIsRequired ??
    //       "Bio name is required";
    // } else {
    //   bioError = "";
    // }

    notifyListeners();
    return fullNameError.isEmpty && emailError.isEmpty && mobileError.isEmpty;
    websiteError.isEmpty && bioError.isEmpty;
  }

  ProfileProvider() {
    init();
  }

  /// Helper method to get userData safely
  LoginRes? get userData {
    try {
      final str = PrefService.getString(PrefKeys.userData);
      if (str.isNotEmpty) {
        return LoginRes.fromJson(jsonDecode(str));
      }
    } catch (e) {
      print("Error getting userData: $e");
    }
    return null;
  }

  ///Init
  Future<void> init() async {
    await getUserProfileAPI();
  }

  /// Create User Profile API

  Future<bool> createUserProfileAPI(BuildContext context) async {
    if (userData == null || userData?.id == null) {
      showErrorMsg("User data is missing. Please log in again.");
      return false;
    }

    print(
      "websiteController.text.trim()  ----- ${websiteController.text.trim()}",
    );


    createUserLoader = true;
    notifyListeners();

    String? profileImagePath = selectedImage?.path;

    // Optional image validation
    if (profileImagePath != null) {
      final imageFile = File(profileImagePath);
      if (!await imageFile.exists()) {
        showErrorMsg("Profile image file is invalid. Please select again.");
        createUserLoader = false;
        notifyListeners();
        return false;
      }
    }

    // Call backend API with multipart form (profile image optional)
    String fcmToken = PrefService.getString(PrefKeys.fcmToken);
    if (profileImagePath != null) {
      final result = await RatingProfileAPIS.createUserProfileAPI(
        userId: userData!.id!,
        profileImagePath: profileImagePath ?? "",
        website: websiteController.text.trim(),
        bio: bioController.text.trim(),
      );

      if (result != null && result.statusCode == 200) {
        // Update user profile locally or via other API
        await AuthApis.userUpdateProfile(
          userId: userData?.id,
          profileImage: profileImagePath,
          fcmToken: fcmToken,
        );
        notifyListeners();
        return true;
      } else {
        showErrorMsg("Failed to create profile. Please try again.");
        notifyListeners();
        return false;
      }
    } else {
      final result = await RatingProfileAPIS.createUserProfileAPI(
        userId: userData!.id!,

        website: websiteController.text.trim(),
        bio: bioController.text.trim(),
      );
      if (result != null && result.statusCode == 200) {
        // Update user profile locally or via other API
        await AuthApis.userUpdateProfile(
          userId: userData?.id,
          bio: bioController.text.trim(),
          website: websiteController.text.trim(),
          fcmToken: fcmToken,
        );
        print("Profile created successfully");
        notifyListeners();
        return true;
      } else {
        print("Failed to create profile.");
        showErrorMsg("Failed to create profile. Please try again.");
        notifyListeners();
        return false;
      }
    }

    createUserLoader = false;
  }

  ///Get User Profile API
  Future<void> getUserProfileAPI() async {
    if (userData == null || userData?.id == null) return;
    loader = true;
    notifyListeners();

    try {
      final result = await AuthApis.getUserProfile(userId: userData!.id!);
      if (result != null) {
        profileData = result;
        fullNameController.text = result.fullName ?? userData?.fullName ?? '';
        emailController.text = result.email ?? userData?.email ?? '';
        mobileController.text =
            result.phoneNumber ?? userData?.phoneNumber ?? '';
        websiteController.text = profileData?.website ?? "";
        bioController.text = profileData?.bio ?? "";
      }
    } catch (e) {
      print("❌ Error fetching profile: $e");
    }

    loader = false;
    notifyListeners();
  }

  /// Update User Profile API
  Future<bool> userUpdateAPI(BuildContext context) async {
    if (!isFormValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required fields correctly"),
        ),
      );
      return false;
    }

    if (userData == null || userData?.id == null) {
      showErrorMsg("User Data not found!");
      return false;
    }

    loader = true;
    notifyListeners();

    try {
      String fcmToken = PrefService.getString(PrefKeys.fcmToken);

      bool updateSuccess = false;

      // If a new image is selected, create a new profile
      if (selectedImage != null ||
          bioController.text.isNotEmpty ||
          websiteController.text.isNotEmpty) {
        final createSuccess = await createUserProfileAPI(context);
        if (!createSuccess) {
          return false; // Exit if profile creation fails
        }
        updateSuccess = true; // Mark as successful if image upload worked
      } else {
        // Update existing profile without image
        final updateResult = await AuthApis.userUpdateProfile(
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          phoneNumber: mobileController.text.trim(),
          userId: userData!.id!,
          profileImage: null,
          website: websiteController.text,
          bio: bioController.text,
          // No new image
          fcmToken: fcmToken,
        );
        updateSuccess = updateResult;
      }

      if (updateSuccess) {
        await getUserProfileAPI(); // Refresh profile data
        if (context.mounted) {
          Navigator.pop(context); // Close the screen
        }
        return true;
      } else {
        showErrorMsg("Failed to update profile. Please try again.");
        return false;
      }
    } catch (e) {
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error updating profile: $e"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    } finally {
      loader = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    super.dispose();
  }
}
