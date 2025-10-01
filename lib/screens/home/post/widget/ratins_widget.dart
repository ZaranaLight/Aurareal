import 'package:aura_real/aura_real.dart';

Future<double?> showRatingDialog(
  BuildContext context,
  double postRating, {
  VoidCallback? onSubmit,
  bool? loading,
  bool? isProfile = false,
}) async {
  double selectedRating = 0; // Start with all stars unfilled (0-5 stars)
  const double perStarValue = 0.2; // 1 star = 0.2 raw value

  final result = await showDialog<double?>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => StatefulBuilder(
          builder:
              (context, setDialogState) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                title: Column(
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).pop(null),
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(bottom: 15),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                              color: ColorRes.red,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: ColorRes.white,
                              size: 15,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                    Text(
                      isProfile!
                          ? context.l10n?.rateThisProfile ?? "Rate this profile"
                          : context.l10n?.rateThisPost ?? "Rate this post",
                      style: styleW700S24.copyWith(
                        color: ColorRes.primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 20),
                      StarRatingWidget(
                        rating: 0, // Always unfilled initially
                        size: 30.0,
                        activeColor: ColorRes.primaryColor,
                        inactiveColor: ColorRes.primaryColor.withValues(
                          alpha: 0.3,
                        ),
                        onRatingChanged: (rating) {
                          setDialogState(() {
                            selectedRating = rating; // Store star count (1-5)
                          });
                        },
                      ),
                      const SizedBox(height: 15),
                      Text(
                        selectedRating > 0
                            ? 'Selected: ${selectedRating.toInt()} ${selectedRating.toInt() == 1 ? 'star' : 'stars'}'
                            : 'Tap stars to rate',
                        style:
                            selectedRating > 0
                                ? styleW500S14.copyWith(
                                  color: ColorRes.primaryColor,
                                )
                                : styleW400S13.copyWith(color: ColorRes.grey),
                      ),
                    ],
                  ),
                ),
                actions: [
                  Center(
                    child: Container(
                      width: 225.pw,
                      padding: EdgeInsets.only(top: 15.ph),
                      child: SubmitButton(
                        height: 45.ph,
                        loading: loading ?? false,
                        raduis: 15,
                        onTap:
                            loading == true || selectedRating == 0
                                ? null
                                : () {
                                  // Return star count (1-5) to PostCard
                                  Navigator.of(context).pop(selectedRating);
                                  if (onSubmit != null) onSubmit();
                                },
                        title:
                            postRating > 0
                                ? (context.l10n?.update ?? "Update")
                                : (context.l10n?.submit ?? "Submit"),
                        style: styleW600S12.copyWith(color: ColorRes.white),
                      ),
                    ),
                  ),
                ],
              ),
        ),
  );

  return result; // Returns star count (1-5) or null
}
