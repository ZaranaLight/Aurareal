import 'package:aura_real/aura_real.dart';
import 'package:aura_real/screens/home/post/widget/star_rate_2_widget.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onTap;
  final VoidCallback onTapPost;
  final bool? loading;
  final Future<double?> Function(double rating)? onRatingSubmitted;
  final Function(String rating)? onCommentSubmitted;

  const PostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.onRatingSubmitted,
    this.onCommentSubmitted,
    this.loading = false,
    required this.onTapPost,
  });

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  double? _localRawRating;
  int _totalPoints = 0;
  int _localCommentCount = 0;
  String? _commentString;
  bool _isCommentTapped = false;
  late PostModel _localPost; // local mutable copy
  static const int POINTS_PER_STAR = 20;
  static const int MAX_POINTS = 100;
  static const double RAW_PER_STAR = 0.2; // 1 star = 0.2 raw

  @override
  void initState() {
    super.initState();
    _localPost = widget.post;
    _updateStarFromAPI(widget.post.postRating ?? 0.0);
    _localCommentCount = widget.post.commentsCount ?? 0;
    _commentString = widget.post.content ?? "";
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ⭐ Only update if API actually changed and user hasn't just updated locally
    if (oldWidget.post.postRating != widget.post.postRating &&
        widget.post.postRating != null &&
        widget.post.postRating != 0.0) {
      setState(() => _updateStarFromAPI(widget.post.postRating!));
    }

    if (oldWidget.post.commentsCount != widget.post.commentsCount) {
      _localCommentCount = widget.post.commentsCount ?? 0;
    }
    if (oldWidget.post.content != widget.post.content) {
      _commentString = widget.post.content ?? "";
    }
  }

  /// Display: Show only portion out of 100 points (max 5 stars)
  void _updateStarFromAPI(double apiRawRating) {
    // ✅ don’t reset to 0.0 unnecessarily
    if (apiRawRating <= 0) return;

    _apiRawRating = apiRawRating;
    _starValue = (_apiRawRating / RAW_PER_STAR).clamp(0.0, 5.0);
  }

  double _apiRawRating = 0.0; // backend rating (0.0-1.0)
  bool? isRated = false;

  /// Convert dialog star rating (1-5) to raw value (0.2-1.0) and submit to API
  void _handleRatingSubmitted(double dialogStars) async {
    if (widget.loading == true) return;

    final previousRawRating = _apiRawRating;
    final selectedRaw = dialogStars * RAW_PER_STAR;

    setState(() {
      // ✅ Optimistic cumulative update
      _apiRawRating = previousRawRating + selectedRaw;
      _starValue = (_apiRawRating / RAW_PER_STAR).clamp(0.0, 5.0);
    });

    try {
      if (widget.onRatingSubmitted != null) {
        // Send only selectedRaw (this user’s rating) to API
        final updatedRaw = await widget.onRatingSubmitted!(dialogStars);

        if (updatedRaw != null) {
          // ✅ Backend returns final cumulative rating
          _apiRawRating = updatedRaw;
          _starValue = (_apiRawRating / RAW_PER_STAR).clamp(0.0, 5.0);

          _localPost = _localPost.copyWith(
            postRating: updatedRaw,
            isRated: true,
          );
          isRated = true;
          print("isRated==================== ${isRated}");
        }
      }

      setState(() {});
      showToast("Rating submitted successfully!");
    } catch (e) {
      // ❌ revert on failure
      _apiRawRating = previousRawRating;
      _starValue = previousRawRating / RAW_PER_STAR;
      setState(() {});
      showToast("Failed to submit rating. Try again.");
    }
  }

  int get _displayPoints => _totalPoints;

  // double get _starValue => (_totalPoints / POINTS_PER_STAR).clamp(0.0, 5.0);
  double _starValue = 0.0; // 0-5 stars
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Profile Section
        InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Constants.horizontalPadding,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorRes.primaryColor, width: 2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: CachedImage(
                      _getProfileImageUrl(),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.userId?.fullName ?? "Unknown",
                      style: styleW600S12,
                    ),
                    const SizedBox(height: 4),
                    if (widget.post.userId?.profile?.ratingsAvg != null &&
                        (widget.post.userId?.profile?.ratingsAvg ?? 0) > 0)
                      Row(
                        children: [
                          SvgAsset(
                            imagePath: AssetRes.starFillIcon,
                            color: ColorRes.yellowColor,
                            height: 16.ph,
                            width: 16.pw,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.post.userId!.profile!.ratingsAvg!
                                .toStringAsFixed(2),
                            style: styleW600S12,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Post Media
        buildMedia(context, widget.post, widget.onTapPost),

        10.ph.spaceVertical,

        // Rating & Comment Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Rating Section
              InkWell(
                onTap: () async {
                  if (widget.loading == true) return;

                  print("isRated---- on tap --- ${isRated}");
                  if (isRated!) {
                    return;
                  }
                  if (widget.post.isRated == true) {
                    showToast("You have already rated this post");
                    return;
                  }

                  final selectedRating = await showRatingDialog(
                    context,
                    _localRawRating ?? 0.0,
                    loading: widget.loading,
                    onSubmit: () {},
                  );

                  if (selectedRating != null) {
                    // selectedRating is 1-5 stars from dialog
                    _handleRatingSubmitted(selectedRating.toDouble());
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StarRating(
                          rating: _starValue, // use 0-5 stars including partial
                          activeColor: ColorRes.primaryColor,
                          inactiveColor: ColorRes.primaryColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _apiRawRating.toStringAsFixed(1),
                          // widget.post.postRating!.toStringAsFixed(1),
                          // shows backend raw value like 1.0
                          style: styleW700S16,
                        ),
                      ],
                    ),
                    if (_totalPoints == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          context.l10n?.rateThisPost ?? "Rate this post",
                          style: styleW400S13.copyWith(
                            color: ColorRes.primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Comment Section
              InkWell(
                onTap: () async {
                  if (widget.loading == true) return;
                  setState(() => _isCommentTapped = true);

                  try {
                    final postsProvider = Provider.of<PostsProvider>(
                      context,
                      listen: false,
                    );
                    await postsProvider.getAllCommentListAPI(
                      widget.post.id!,
                      showLoader: true,
                      resetData: true,
                    );

                    await openCustomDraggableBottomSheet(
                      context,
                      title: context.l10n?.comments ?? "Comments",
                      customChild: ChangeNotifierProvider.value(
                        value: postsProvider,
                        child: Consumer<PostsProvider>(
                          builder: (context, provider, _) {
                            return CommentsWidget(
                              post: widget.post,
                              comments: provider.commentListResponse,
                              onCommentSubmitted: _handleCommentSubmitted,
                            );
                          },
                        ),
                      ),
                      showButtons: false,
                      borderRadius: 20,
                      padding: const EdgeInsets.all(0),
                    );
                  } catch (e) {
                    print("Error opening comment bottom sheet: $e");
                  }
                },
                child: Row(
                  children: [
                    SvgAsset(
                      imagePath: AssetRes.commentIcon,
                      height: 22,
                      width: 22,
                      color: ColorRes.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Text(_localCommentCount.toString(), style: styleW700S16),
                  ],
                ),
              ),
            ],
          ),
        ),

        10.ph.spaceVertical,
      ],
    );
  }

  void _handleCommentSubmitted(String comment) {
    if (comment.trim().isEmpty) return;
    widget.onCommentSubmitted?.call(comment);
    setState(() {
      _localCommentCount += 1;
    });
  }

  Widget buildMedia(
    BuildContext context,
    PostModel post,
    VoidCallback onTapPost,
  ) {
    if (post.media != null && post.media!.type == 1) {
      final videoUrl = EndPoints.domain + post.media!.url!.toBackslashPath();
      return GestureDetector(
        onTap: onTapPost,
        child: FutureBuilder<File?>(
          future: generateVideoThumbnail(videoUrl),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Container(
                height: 390,
                width: double.infinity,
                color: Colors.black,
                child: const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 60,
                ),
              );
            }
            return Stack(
              alignment: Alignment.center,
              children: [
                Image.file(
                  snapshot.data!,
                  height: 390,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 60,
                ),
              ],
            );
          },
        ),
      );
    } else {
      final imageUrl =
          post.media?.url != null
              ? EndPoints.domain + post.media!.url!.toBackslashPath()
              : "";
      return GestureDetector(
        onTap: onTapPost,
        child: CachedImage(imageUrl, height: 390.0, fit: BoxFit.cover),
      );
    }
  }

  String _getProfileImageUrl() {
    final userId = widget.post.userId;
    if (userId?.profile?.profileImage == null) return '';
    return EndPoints.domain + userId!.profile!.profileImage!.toBackslashPath();
  }
}
