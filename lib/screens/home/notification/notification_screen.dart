import 'package:aura_real/aura_real.dart';
import 'package:aura_real/screens/home/notification/notification_provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const routeName = "notification_screen";

  static Widget builder(BuildContext context) {
    return ChangeNotifierProvider<NotificationProvider>(
      create: (c) => NotificationProvider(),
      child: const NotificationScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: SafeArea(
            child: Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Column(
                children: [
                  8.ph.spaceVertical,
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Constants.horizontalPadding,
                    ),
                    child: AppBackIcon(title: context.l10n?.notificationsCap),
                  ),
                  Expanded(
                    child: StackedLoader(
                      loading: provider.loader,
                      child: CustomListView(
                        padding: EdgeInsets.only(
                          bottom: Constants.horizontalPadding + 50,
                        ),
                        itemCount:
                            provider.loader
                                ? 0
                                : provider.notificationList.length + 1,
                        // +1 for loader/noMore
                        showEmptyWidget:
                            !provider.loader &&
                            provider.hasMoreData &&
                            provider.notificationList.isEmpty,
                        onRefresh:
                            () =>
                                provider.getAllNotificationAPI(resetData: true),
                        separatorBuilder: (p0, p1) => SizedBox(height: 16.ph),
                        itemBuilder: (context, index) {
                          if (index >= provider.notificationList.length) {
                            if (!provider.hasMoreData) {
                              return Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: Text(
                                    'No more items',
                                    style: styleW500S12.copyWith(
                                      color: ColorRes.grey,
                                    ),
                                  ),
                                ),
                              );
                            }
                            if (!provider.isApiCalling) {
                              provider.getAllNotificationAPI();
                            }
                            return SizedBox(
                              height: 100.ph,
                              child: const SmallLoader(),
                            );
                          }

                          final notification = provider.notificationList[index];

                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.pw,
                              vertical: 12.ph,
                            ),
                            child: Row(
                              children: [
                                // Profile Image
                                Container(
                                  width: 57.pw,
                                  height: 57.ph,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          notification
                                                      .userId
                                                      ?.profile
                                                      ?.profileImage ==
                                                  null
                                              ? ColorRes.primaryColor
                                              : Colors.grey.shade300,
                                      width: 2,
                                    ),
                                  ),
                                  child:
                                      notification
                                                  .userId
                                                  ?.profile
                                                  ?.profileImage ==
                                              null
                                          ? Center(
                                            child: Text(
                                              getUserInitials(
                                                notification.userId?.fullName ??
                                                    "",
                                              ),
                                              style: styleW700S18.copyWith(
                                                color: ColorRes.primaryColor,
                                              ),
                                            ),
                                          )
                                          : ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              28.5,
                                            ),
                                            child: CachedImage(
                                              EndPoints.domain +
                                                  (notification
                                                          .userId
                                                          ?.profile
                                                          ?.profileImage
                                                          ?.toBackslashPath() ??
                                                      ""),
                                              height: 57.ph,
                                              width: 57.pw,
                                            ),
                                          ),
                                ),

                                SizedBox(width: 12.pw),

                                // Notification Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification.title ?? "",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: styleW600S16.copyWith(
                                          color: Colors.black87,
                                        ),
                                      ),
                                      SizedBox(height: 4.ph),
                                      Text(
                                        notification.body ?? "",
                                        style: styleW400S12.copyWith(
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 4.ph),
                                      Text(
                                        (notification.timeAgo?.toLowerCase() ==
                                                "1 day ago")
                                            ? (notification.createdAt
                                                .toString()
                                                .toTimeAgoOrDate()) // show createdAt
                                            : notification.timeAgo ?? "",
                                        style: styleW400S12.copyWith(
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: StackedLoader(
                  //     loading: provider.loader,
                  //     child: CustomListView(
                  //       itemCount: provider.notificationList.length,
                  //       showEmptyWidget:
                  //           !provider.loader &&
                  //           provider.hasMoreData &&
                  //           provider.notificationList.isEmpty,
                  //       onRefresh:
                  //           () =>
                  //               provider.getAllNotificationAPI(resetData: true),
                  //       separatorBuilder: (p0, p1) => SizedBox(height: 16.ph),
                  //       itemBuilder: (context, index) {
                  //         if (index >= provider.notificationList.length) {
                  //           if (!provider.hasMoreData) {
                  //             return Padding(
                  //               padding: EdgeInsets.all(16),
                  //               child: Center(
                  //                 child: Text(
                  //                   'No more items',
                  //                   style: styleW500S12.copyWith(
                  //                     color: ColorRes.grey,
                  //                   ),
                  //                 ),
                  //               ),
                  //             );
                  //           }
                  //           if (!provider.isApiCalling) {
                  //             provider.getAllNotificationAPI();
                  //           }
                  //           return SizedBox(
                  //             height: 100.ph,
                  //             child: const SmallLoader(),
                  //           );
                  //         }
                  //
                  //         return Container(
                  //           padding: EdgeInsets.symmetric(
                  //             horizontal: 16.pw,
                  //             vertical: 12.ph,
                  //           ),
                  //           child: Row(
                  //             children: [
                  //               // Profile Image
                  //               Container(
                  //                 width: 57.pw,
                  //                 height: 57.ph,
                  //                 decoration: BoxDecoration(
                  //                   shape: BoxShape.circle,
                  //                   border: Border.all(
                  //                     color:
                  //                         provider
                  //                                     .notificationList[index]
                  //                                     .userId
                  //                                     ?.profile
                  //                                     ?.profileImage ==
                  //                                 null
                  //                             ? ColorRes.primaryColor
                  //                             : Colors.grey.shade300,
                  //                     width: 2,
                  //                   ),
                  //                 ),
                  //                 child:
                  //                     provider
                  //                                 .notificationList[index]
                  //                                 .userId
                  //                                 ?.profile
                  //                                 ?.profileImage ==
                  //                             null
                  //                         ? Center(
                  //                           child: Text(
                  //                             getUserInitials(
                  //                               provider
                  //                                       .notificationList[index]
                  //                                       .userId
                  //                                       ?.fullName ??
                  //                                   "",
                  //                             ),
                  //                             style: styleW700S18.copyWith(
                  //                               color: ColorRes.primaryColor,
                  //                             ),
                  //                           ),
                  //                         )
                  //                         : ClipRRect(
                  //                           borderRadius: BorderRadius.circular(
                  //                             28.5,
                  //                           ),
                  //                           child: CachedImage(
                  //                             EndPoints.domain +
                  //                                 (provider
                  //                                         .notificationList[index]
                  //                                         .userId
                  //                                         ?.profile
                  //                                         ?.profileImage
                  //                                         ?.toBackslashPath() ??
                  //                                     ""),
                  //                             height: 57.ph,
                  //                             width: 57.pw,
                  //                           ),
                  //                         ),
                  //               ),
                  //
                  //               SizedBox(width: 12.pw),
                  //
                  //               // Notification Content
                  //               Expanded(
                  //                 child: Column(
                  //                   crossAxisAlignment:
                  //                       CrossAxisAlignment.start,
                  //                   children: [
                  //                     // User Name
                  //                     Text(
                  //                       provider
                  //                               .notificationList[index]
                  //                               .title ??
                  //                           "",
                  //                       maxLines: 1,
                  //                       overflow: TextOverflow.ellipsis,
                  //                       style: styleW600S16.copyWith(
                  //                         color: Colors.black87,
                  //                       ),
                  //                     ),
                  //
                  //                     SizedBox(height: 4.ph),
                  //
                  //                     // Notification Message
                  //                     Text(
                  //                       provider.notificationList[index].body ??
                  //                           "",
                  //                       style: styleW400S12.copyWith(
                  //                         color: Colors.grey.shade600,
                  //                       ),
                  //                       maxLines: 2,
                  //                       overflow: TextOverflow.ellipsis,
                  //                     ),
                  //
                  //                     SizedBox(height: 4.ph),
                  //
                  //                     /// Time
                  //                     Text(
                  //                       provider.notificationList[index].timeAgo
                  //                           .toString(),
                  //                       style: styleW400S12.copyWith(
                  //                         color: Colors.grey.shade500,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         );
                  //       },
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
