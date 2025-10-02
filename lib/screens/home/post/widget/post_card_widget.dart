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
    required this.onTapPost,
    this.loading = false,
    this.onRatingSubmitted,
    this.onCommentSubmitted,
  });

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  late PostModel _localPost;
  int _localCommentCount = 0;
  String? _commentString;

  double _apiRawRating = 0.0; // 0–5 stars
  bool _hasRated = false; // lock after first rating

  @override
  void initState() {
    super.initState();
    _initLocalData();
  }

  void _initLocalData() {
    _localPost = widget.post;
    _apiRawRating =
        double.tryParse(widget.post.postRating?.toString() ?? "0") ?? 0.0;
    _localCommentCount = widget.post.commentsCount ?? 0;
    _commentString = widget.post.content ?? "";
    _hasRated = widget.post.isRated ?? false; // initial lock
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Always sync rating from widget.post if it has changed
    if (oldWidget.post.postRating != widget.post.postRating &&
        widget.post.postRating != null) {
      setState(() {
        _apiRawRating =
            double.tryParse(widget.post.postRating.toString()) ?? 0.0;
      });
    }

    // ✅ Sync isRated status
    if (oldWidget.post.isRated != widget.post.isRated) {
      setState(() {
        _hasRated = widget.post.isRated ?? false;
      });
    }

    // Update comment count
    if (oldWidget.post.commentsCount != widget.post.commentsCount) {
      setState(() {
        _localCommentCount = widget.post.commentsCount ?? 0;
      });
    }

    // Update content
    if (oldWidget.post.content != widget.post.content) {
      setState(() {
        _commentString = widget.post.content ?? "";
      });
    }
  }

  Future<void> _handleRatingSubmitted(double stars) async {
    if (widget.loading == true || _hasRated) return;

    // Lock locally
    setState(() {
      _apiRawRating = (_apiRawRating + stars).clamp(0, 5);
      _hasRated = true;
      _localPost = _localPost.copyWith(
        postRating: _apiRawRating,
        isRated: true,
      );
    });

    try {
      if (widget.onRatingSubmitted != null) {
        final updatedRaw = await widget.onRatingSubmitted!(stars * 20);

        if (updatedRaw != null) {
          final serverRating = (updatedRaw / 20).clamp(0, 5);
          setState(() {
            _apiRawRating = serverRating.toDouble();
            _localPost = _localPost.copyWith(
              postRating: serverRating.toDouble(),
              isRated: true,
            );
          });
          showToast("Rating submitted successfully!");
        } else {
          showToast("Failed to update rating");
        }
      }
    } catch (e) {
      showToast("Failed to submit rating. Try again.");
    }
  }

  void _handleCommentSubmitted(String comment) {
    if (comment.trim().isEmpty) return;
    widget.onCommentSubmitted?.call(comment);
    setState(() {
      _localCommentCount += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.read<AppProvider>().locale?.languageCode == 'ar';
    final stars = _apiRawRating.clamp(0, 5);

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
                    child:
                        _getProfileImageUrl().isNotEmpty
                            ? CachedImage(
                              _getProfileImageUrl(),
                              fit: BoxFit.cover,
                            )
                            : Container(
                              color: ColorRes.white,
                              // background for initials
                              alignment: Alignment.center,
                              child: Text(
                                _getUserInitials(),
                                style: styleW700S14.copyWith(
                                  color: ColorRes.primaryColor,
                                ),
                              ),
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
                    if ((widget.post.userId?.profile?.ratingsAvg ?? 0) > 0)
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
        buildMedia(context, _localPost, widget.onTapPost),
        10.ph.spaceVertical,

        // Rating & Comment Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ⭐ Rating Section
              Expanded(
                child: InkWell(
                  onTap: () async {
                    if (widget.loading == true || _hasRated) {
                      showToast("You have already rated this post");
                      return;
                    }
                    final selectedRating = await showRatingDialog(
                      context,
                      // stars.toDouble(),
                      _apiRawRating.toDouble(),
                      loading: widget.loading,
                      onSubmit: () {},
                    );
                    if (selectedRating != null) {
                      _handleRatingSubmitted(selectedRating.toDouble());
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StarRating(
                            rating: stars.toDouble(),
                            activeColor: ColorRes.primaryColor,
                            inactiveColor: ColorRes.primaryColor,
                            isArabic: isArabic,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _apiRawRating.toString(),
                            // _apiRawRating > 0
                            //     ? _apiRawRating.toStringAsFixed(1)
                            //     : "0.0",
                            style: styleW700S16,
                          ),
                        ],
                      ),
                      if (_apiRawRating == 0 && !_hasRated)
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
              ),

              /// 💬 Comment Section
              InkWell(
                onTap: () async {
                  if (widget.loading == true) return;
                  try {
                    final postsProvider = Provider.of<PostsProvider>(
                      context,
                      listen: false,
                    );
                    await postsProvider.getAllCommentListAPI(
                      _localPost.id!,
                      showLoader: true,
                      resetData: true,
                    );
                    await openCustomDraggableBottomSheet(
                      context,
                      title: context.l10n?.comments ?? "Comments",
                      customChild: ChangeNotifierProvider.value(
                        value: postsProvider,
                        child: Consumer<PostsProvider>(
                          builder:
                              (context, provider, _) => CommentsWidget(
                                post: _localPost,
                                comments: provider.commentListResponse,
                                onCommentSubmitted: _handleCommentSubmitted,
                              ),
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
    final userId = _localPost.userId;
    if (userId?.profile?.profileImage == null) return '';
    return EndPoints.domain + userId!.profile!.profileImage!.toBackslashPath();
  }

  // Get initials from full name
  String _getUserInitials() {
    final name = _localPost.userId?.fullName ?? '';
    if (name.isEmpty) return '';
    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    } else {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
  }
}
