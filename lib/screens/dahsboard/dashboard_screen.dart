import 'package:aura_real/aura_real.dart';
import 'package:aura_real/screens/auth/your_location/your_location_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const routeName = "dashboard";

  static Widget builder(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<YourLocationProvider>(
          create: (c) => YourLocationProvider(isComeFromSplash: false),
        ),
        ChangeNotifierProvider<DashboardProvider>(
          create: (c) => DashboardProvider(),
        ),
      ],
      child: const DashboardScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Main Content
          IndexedStack(
            index: dashboardProvider.selectedIndex,
            children: [
              HomeScreen(),
              RatingScreen(),
              ChatScreen(),
              SettingScreen(),
            ],
          ),

          // Fixed Bottom Navigation Bar - FORCE LTR LAYOUT
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Directionality(
              // Force LTR direction to maintain navigation order
              textDirection: TextDirection.ltr,
              child: _buildBottomNavigationBar(context, dashboardProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(
      BuildContext context,
      DashboardProvider provider,
      ) {
    return Container(
      height: 80,
      constraints: BoxConstraints(maxWidth: 100.w),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 60,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            context,
            index: 0,
            icon: provider.selectedIndex == 0
                ? AssetRes.homeDarkIcon
                : AssetRes.homeIcon,
            label: context.l10n?.home ?? "Home",
            provider: provider,
          ),
          _buildNavItem(
            context,
            index: 1,
            icon: provider.selectedIndex == 1
                ? AssetRes.starDarkIcon
                : AssetRes.starIcon,
            label: context.l10n?.rating ?? "Rating",
            provider: provider,
          ),
          _buildNavItem(
            context,
            index: 2,
            icon: provider.selectedIndex == 2
                ? AssetRes.msgDarkIcon
                : AssetRes.msgGrayIcon,
            label: context.l10n?.privateChat ?? "Private Chat",
            provider: provider,
          ),
          _buildNavItem(
            context,
            index: 3,
            icon: provider.selectedIndex == 3
                ? AssetRes.settingDarkIcon
                : AssetRes.settingGrayIcon,
            label: context.l10n?.setting ?? "Settings",
            provider: provider,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, {
        required int index,
        required String icon,
        required String label,
        required DashboardProvider provider,
      }) {
    final bool isSelected = provider.selectedIndex == index;
    final bool isRTL = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      onTap: () => provider.setSelectedIndex(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorRes.primaryColor.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: isRTL
              ? _buildRTLChildren(isSelected, icon, label, context)
              : _buildLTRChildren(isSelected, icon, label, context),
        ),
      ),
    );
  }

  List<Widget> _buildLTRChildren(bool isSelected, String icon, String label, BuildContext context) {
    return [
      SvgAsset(
        imagePath: icon,
        color: isSelected ? ColorRes.primaryColor : Colors.grey[600],
      ),
      if (isSelected) ...[
        const SizedBox(width: 8),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: isSelected ? 1.0 : 0.0,
          child: Text(
            label,
            style: styleW500S12.copyWith(color: ColorRes.primaryColor),
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildRTLChildren(bool isSelected, String icon, String label, BuildContext context) {
    return [
      if (isSelected) ...[
        AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: isSelected ? 1.0 : 0.0,
          child: Text(
            label,
            style: styleW500S12.copyWith(color: ColorRes.primaryColor),
          ),
        ),
        const SizedBox(width: 8),
      ],
      SvgAsset(
        imagePath: icon,
        color: isSelected ? ColorRes.primaryColor : Colors.grey[600],
      ),
    ];
  }

  // Widget _buildNavItem(
  //     BuildContext context, {
  //       required int index,
  //       required String icon,
  //       required String label,
  //       required DashboardProvider provider,
  //     }) {
  //   final bool isSelected = provider.selectedIndex == index;
  //
  //   return GestureDetector(
  //     onTap: () => provider.setSelectedIndex(index),
  //     child: AnimatedContainer(
  //       duration: const Duration(milliseconds: 300),
  //       curve: Curves.easeInOut,
  //       padding: EdgeInsets.symmetric(
  //         horizontal: isSelected ? 16 : 12,
  //         vertical: 8,
  //       ),
  //       decoration: BoxDecoration(
  //         color: isSelected
  //             ? ColorRes.primaryColor.withValues(alpha: 0.16)
  //             : Colors.transparent,
  //         borderRadius: BorderRadius.circular(20),
  //       ),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           SvgAsset(
  //             imagePath: icon,
  //             color: isSelected ? ColorRes.primaryColor : Colors.grey[600],
  //           ),
  //           if (isSelected) ...[
  //             const SizedBox(width: 8),
  //             AnimatedOpacity(
  //               duration: const Duration(milliseconds: 300),
  //               opacity: isSelected ? 1.0 : 0.0,
  //               child: Text(
  //                 label,
  //                 style: styleW500S12.copyWith(color: ColorRes.primaryColor),
  //               ),
  //             ),
  //           ],
  //         ],
  //       ),
  //     ),
  //   );
  // }
}