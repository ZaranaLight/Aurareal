import 'package:aura_real/aura_real.dart';
import 'package:aura_real/screens/home/post/widget/star_rate_2_widget.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onTap;
  final VoidCallback onTapPost;
  final bool? loading;
  final Function(double rating)? onRatingSubmitted;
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
  late double _localRawRating; // Internal value (0.0 - 1.0)
  late double _displayAccumulator; // cumulative display (0.0–...)
  int _localCommentCount = 0;
  String? _commentString;
  bool _isCommentTapped = false;

  static const double PER_STAR_VALUE = 0.2; // 1 star = 0.2 internal
  static const double MAX_RATING = 1.0; // Max internal value

  @override
  void initState() {
    super.initState();
    _updateLocalRating(widget.post.postRating ?? 0.0);
    _localCommentCount = widget.post.commentsCount ?? 0;
    _commentString = widget.post.content ?? "";
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.postRating != widget.post.postRating) {
      setState(() {
        _updateLocalRating(widget.post.postRating ?? 0.0);
      });
    }
    if (oldWidget.post.commentsCount != widget.post.commentsCount) {
      _localCommentCount = widget.post.commentsCount ?? 0;
    }
    if (oldWidget.post.content != widget.post.content) {
      _commentString = widget.post.content ?? "";
    }
  }

  /// Converts API rating to local raw rating (0.0–1.0)
  void _updateLocalRating(double apiRating) {
    // Case 1: API sends stars (1–5)
    if (apiRating >= 1.0 && apiRating <= 5.0) {
      _localRawRating = (apiRating * PER_STAR_VALUE).clamp(0.0, MAX_RATING);
      _displayAccumulator = _localRawRating.toListDisplay();
    }
    // Case 2: API sends raw cumulative (0.0–1.0, e.g. 0.12)
    else {
      _localRawRating = apiRating.clamp(0.0, MAX_RATING);
      _displayAccumulator = _localRawRating; // ✅ keep 0.12 as-is
    }
  }

  void _handleCommentSubmitted(String comment) {
    if (comment.trim().isEmpty) return;
    widget.onCommentSubmitted?.call(comment);
    setState(() {
      _localCommentCount += 1;
    });
  }

  double get _displayRating => _displayAccumulator;

  void _handleRatingSubmitted(double starRating) async {
    if (widget.loading == true) return;

    // Convert star selection → raw value (0.2–1.0)
    final newRaw = starRating * PER_STAR_VALUE;

    // Convert star selection → display value (0.02–0.10)
    final newDisplay = starRating / 5.0 * 0.10;

    setState(() {
      // ✅ Cumulative totals
      _displayAccumulator = (_displayAccumulator + newDisplay);
      _localRawRating = (_localRawRating + newRaw).clamp(0.0, double.infinity);
    });

    try {
      if (widget.onRatingSubmitted != null) {
        // Send cumulative raw value if you want total rating
        // await widget.onRatingSubmitted!(_localRawRating);
        await widget.onRatingSubmitted!(newRaw);
      }

      showToast("Rating submitted successfully!");
    } catch (e) {
      // Revert cumulative if API fails
      setState(() {
        _displayAccumulator = (_displayAccumulator - newDisplay);
        _localRawRating = (_localRawRating - newRaw).clamp(0.0, 1.0);
      });
      showToast("Failed to submit rating. Try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// Profile Section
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

        /// Post Media
        buildMedia(context, widget.post, widget.onTapPost),

        10.ph.spaceVertical,

        /// Rating & Comment Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Rating Section
              InkWell(
                onTap: () async {
                  if (widget.loading == true) return;

                  if (widget.post.isRated == true) {
                    showToast("You have already rated this post");
                    return;
                  }

                  final selectedRating = await showRatingDialog(
                    context,
                    _localRawRating,
                    loading: widget.loading,
                    onSubmit: () {},
                  );

                  print("selected rate1---- ${selectedRating! / 0.2}");
                  print(
                    "selected rate2---- ${selectedRating.toDouble() / 0.2}",
                  );
                  _handleRatingSubmitted(selectedRating.toDouble() / 0.2);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Use StarRating widget with internal raw value
                        StarRating(
                          rating: _displayRating,
                          inactiveColor: ColorRes.primaryColor,
                        ),
                        10.pw.spaceHorizontal,
                        // Display value: shows 0.02, 0.04, 0.06, 0.08, 0.10
                        Text(
                          (_displayRating).toStringAsFixed(2),
                          // widget.post.postRating!.addStarRating(_displayRating).toString(),
                          style: styleW700S16,
                        ),
                      ],
                    ),
                    if (_localRawRating == 0)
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
                              onCommentSubmitted: (val) {
                                _handleCommentSubmitted(val);
                              },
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

/*
COMPLETE RATING FLOW:

1. Initial State (No Rating):
   - _localRawRating = 0.0
   - _displayRating = 0.0 / 10 = 0.00
   - Stars shown: ☆☆☆☆☆

2. User Selects 5 Stars in Dialog:
   - Dialog returns: 5.0
   - _handleRatingSubmitted(5.0) called
   - Conversion: 5.0 × 0.2 = 1.0 (internal raw)
   - Update: _localRawRating = 0.0 + 1.0 = 1.0
   - Display: 1.0 / 10 = 0.10 ✓
   - Stars shown: ⭐⭐⭐⭐⭐
   - API receives: 1.0

3. Second User Rates 3 Stars (Cumulative):
   - Dialog returns: 3.0
   - Conversion: 3.0 × 0.2 = 0.6
   - Update: _localRawRating = 1.0 + 0.6 = 1.0 (clamped)
   - Display: 1.0 / 10 = 0.10 ✓
   - Stars shown: ⭐⭐⭐⭐⭐
   - API receives: 0.6

VALUE TABLE:
Stars | Internal | Display | API Sends
------|----------|---------|----------
1 ⭐   | 0.2      | 0.02    | 0.2
2 ⭐⭐  | 0.4      | 0.04    | 0.4
3 ⭐⭐⭐ | 0.6      | 0.06    | 0.6
4 ⭐⭐⭐⭐ | 0.8    | 0.08    | 0.8
5 ⭐⭐⭐⭐⭐ | 1.0  | 0.10    | 1.0
*/
