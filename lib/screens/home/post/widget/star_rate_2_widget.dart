import 'package:aura_real/aura_real.dart';

class StarRating extends StatelessWidget {
  final double rating; // 0–100 points
  final double size;
  final double space;
  final Color? activeColor;
  final Color inactiveColor;
  final bool isArabic; // ✅ language flag

  const StarRating({
    super.key,
    this.rating = 0.0,
    this.size = 24.0,
    this.space = 8.0,
    this.activeColor,
    this.inactiveColor = Colors.grey,
    this.isArabic = false, // default English
  });

  static const double PER_STAR_VALUE = 20; // 1 star = 20 points
  static const int STARS_COUNT = 5;

  @override
  Widget build(BuildContext context) {
    double clampedRating = rating.clamp(0.0, 100.0);
    double starValue = clampedRating / PER_STAR_VALUE; // 0.0–5.0 stars

    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      children: List.generate(STARS_COUNT, (index) {
        double fillFraction = (starValue - index).clamp(0.0, 1.0);

        return Padding(
          padding: EdgeInsets.only(
            right: !isArabic && index < STARS_COUNT - 1 ? space : 0,
            left: isArabic && index < STARS_COUNT - 1 ? space : 0,
          ),
          child: Stack(
            children: [
              // Empty star
              SvgAsset(
                imagePath: AssetRes.starUnFillIcon,
                width: size,
                height: size,
                color: inactiveColor,
              ),
              // Filled star
              ClipRect(
                clipper: _StarClipper(fillFraction, isArabic),
                child: SvgAsset(
                  imagePath: AssetRes.starFillIcon,
                  width: size,
                  height: size,
                  color: activeColor ?? ColorRes.primaryColor,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// Clipper to fill star left→right (English) or right→left (Arabic)
class _StarClipper extends CustomClipper<Rect> {
  final double fillPercent; // 0.0 – 1.0
  final bool isArabic;

  _StarClipper(this.fillPercent, this.isArabic);

  @override
  Rect getClip(Size size) {
    if (isArabic) {
      // ✅ Fill from right (Arabic)
      return Rect.fromLTRB(
        size.width * (1 - fillPercent),
        0,
        size.width,
        size.height,
      );
    } else {
      // ✅ Fill from left (English)
      return Rect.fromLTRB(
        0,
        0,
        size.width * fillPercent,
        size.height,
      );
    }
  }

  @override
  bool shouldReclip(covariant _StarClipper oldClipper) {
    return oldClipper.fillPercent != fillPercent ||
        oldClipper.isArabic != isArabic;
  }
}

// import 'package:aura_real/aura_real.dart';
//
// class StarRating extends StatelessWidget {
//   final double rating; // now rating is 0-100 points
//   final double size;
//   final double space;
//   final Color? activeColor;
//   final Color inactiveColor;
//
//   const StarRating({
//     super.key,
//     this.rating = 0.0,
//     this.size = 24.0,
//     this.space = 8.0,
//     this.activeColor,
//     this.inactiveColor = Colors.grey,
//   });
//
//   static const double PER_STAR_VALUE = 20; // 1 star = 20 points
//   static const int STARS_COUNT = 5;
//
//   @override
//   Widget build(BuildContext context) {
//     double clampedRating = rating.clamp(0.0, 100.0);
//     double starValue = clampedRating / PER_STAR_VALUE; // 0.0-5.0 stars
//
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: List.generate(STARS_COUNT, (index) {
//         double fillFraction = (starValue - index).clamp(0.0, 1.0);
//
//         return Padding(
//           padding: EdgeInsets.only(right: index < STARS_COUNT - 1 ? space : 0),
//           child: Stack(
//             children: [
//               SvgAsset(
//                 imagePath: AssetRes.starUnFillIcon,
//                 width: size,
//                 height: size,
//                 color: inactiveColor,
//               ),
//               ClipRect(
//                 clipper: _StarClipper(fillFraction),
//                 child: SvgAsset(
//                   imagePath: AssetRes.starFillIcon,
//                   width: size,
//                   height: size,
//                   color: activeColor ?? ColorRes.primaryColor,
//                 ),
//               ),
//             ],
//           ),
//         );
//       }),
//     );
//   }
// }
//
// // Clipper to fill star proportionally
// class _StarClipper extends CustomClipper<Rect> {
//   final double fillPercent; // 0.0 - 1.0 per star
//
//   _StarClipper(this.fillPercent);
//
//   @override
//   Rect getClip(Size size) {
//     // Fill width proportional to fillPercent
//     return Rect.fromLTRB(0, 0, size.width * fillPercent, size.height);
//   }
//
//   @override
//   bool shouldReclip(covariant _StarClipper oldClipper) {
//     return oldClipper.fillPercent != fillPercent;
//   }
// }
