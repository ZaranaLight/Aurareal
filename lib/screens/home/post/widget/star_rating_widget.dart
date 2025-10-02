import 'package:aura_real/aura_real.dart';

class StarRatingWidget extends StatefulWidget {
  final double rating; // 0.0 - 1.0
  final double size;
  final double space;
  final Color? activeColor;
  final Color inactiveColor;
  final ValueChanged<double>? onRatingChanged;
  final bool cumulative;
  final bool isRated;

  const StarRatingWidget({
    super.key,
    this.rating = 0.0,
    this.size = 24.0,
    this.space = 8.0,
    this.activeColor,
    this.inactiveColor = Colors.grey,
    this.onRatingChanged,
    this.cumulative = false,
    this.isRated = false,
  });

  @override
  _StarRatingWidgetState createState() => _StarRatingWidgetState();
}

class _StarRatingWidgetState extends State<StarRatingWidget> {
  late double _rating;

  static const double perStarValue = 0.2; // 1 star = 0.2
  static const double maxRating = 1.0;

  @override
  void initState() {
    super.initState();
    _rating = widget.rating.clamp(0.0, maxRating);
  }

  @override
  void didUpdateWidget(StarRatingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rating != widget.rating) {
      setState(() {
        _rating = widget.rating.clamp(0.0, maxRating);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Convert internal rating (0-1) to star count 0-5
    int fullStars = (_rating / perStarValue).floor();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        String starIcon;

        if (index < fullStars) {
          starIcon = AssetRes.starFillIcon;
        } else {
          starIcon = AssetRes.starUnFillIcon;
        }

        return Padding(
          padding: EdgeInsets.only(right: widget.space),
          child: InkWell(
            onTap: widget.onRatingChanged != null
                ? () {
              if (widget.isRated) {
                showToast("Already rated");
                return;
              }

              setState(() {
                double tappedValue = (index + 1) * perStarValue;
                _rating = widget.cumulative
                    ? (_rating + tappedValue).clamp(0.0, maxRating)
                    : tappedValue; // always full stars
              });

              widget.onRatingChanged!(_rating);
            }
                : null,
            child: SvgAsset(
              imagePath: starIcon,
              width: widget.size,
              height: widget.size,
              color: widget.activeColor,
            ),
          ),
        );
      }),
    );
  }
}
