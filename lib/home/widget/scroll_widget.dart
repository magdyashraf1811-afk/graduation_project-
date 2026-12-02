import 'package:athaar_app/home/tabs/home_tab/icons_button/landmarks_details.dart';
import 'package:athaar_app/home/tabs/home_tab/icons_button/landmarks_list.dart';
import 'package:athaar_app/home/tabs/home_tab/icons_button/musuem_details.dart';
import 'package:athaar_app/home/tabs/home_tab/icons_button/museums_list.dart';
import 'package:athaar_app/home/tabs/home_tab/model/landmark_model.dart';
import 'package:athaar_app/home/tabs/home_tab/model/landmark_service.dart';
import 'package:athaar_app/home/tabs/home_tab/model/museum_model.dart';
import 'package:athaar_app/home/tabs/home_tab/model/museum_service.dart';
import 'package:athaar_app/home/widget/custom_text_form_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_theme_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_image.dart';
import '../../utils/app_routes.dart';
import '../../utils/app_style.dart';
import 'list_view_widget.dart';

class ScrollWidget extends StatefulWidget {
  const ScrollWidget({super.key});

  @override
  State<ScrollWidget> createState() => _ScrollWidgetState();
}

class _ScrollWidgetState extends State<ScrollWidget> {
  late Future<List<MuseumModel>> museumsFuture;
  late Future<List<LandmarkModel>> landmarksFuture;

  @override
  void initState() {
    super.initState();

    museumsFuture = MuseumService.getHomeFeaturedMuseums();
    landmarksFuture = LandmarkService.getHomeFeaturedLandmarks();
  }

  // Retry Museums
  void retryLoading() {
    setState(() {
      museumsFuture = MuseumService.getHomeFeaturedMuseums();
    });
  }

  // Retry Landmarks
  void retryLandmarksLoading() {
    setState(() {
      landmarksFuture = LandmarkService.getHomeFeaturedLandmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDark = themeProvider.isDarkMode();

    final localizations = AppLocalizations.of(context)!;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: height * 0.02),

            // Search
            CustomTextFormField(
              filled: true,
              fillColor: isDark
                  ? AppColors.darkColor
                  : AppColors.whiteColor,
              borderSideColor: isDark
                  ? AppColors.goldAccentColor
                  : AppColors.beigeColor,
              hintText: localizations.search,
              hintStyle: AppStyle.bold16lightGray,
              prefixIcon: Icon(
                Icons.search_outlined,
                color: AppColors.primaryColor,
              ),
            ),

            SizedBox(height: height * 0.02),

            // Featured Museums Title
            Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.primaryColor,
                  size: 25,
                ),
                SizedBox(width: width * 0.01),
                Text(
                  localizations.feature_museums,
                  style: isDark
                      ? AppStyle.bold18White
                      : AppStyle.bold18Black,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MuseumsList(),
                      ),
                    );
                  },
                  child: Text(
                    localizations.see_all,
                    style: AppStyle.bold14Primary,
                  ),
                ),
              ],
            ),

            // Featured Museums API
            FutureBuilder<List<MuseumModel>>(
              future: museumsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const SizedBox(
                    height: 171,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xffd4af37),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return SizedBox(
                    height: 171,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            color: Colors.grey,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Failed to load museums',
                            style: TextStyle(color: Colors.grey),
                          ),
                          TextButton(
                            onPressed: retryLoading,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final museums = snapshot.data ?? [];

                if (museums.isEmpty) {
                  return const SizedBox(
                    height: 171,
                    child: Center(
                      child: Text('No featured museums found'),
                    ),
                  );
                }

                return ListViewWidget(
                  size: 30,
                  style: AppStyle.bold16White,
                  height: 171,
                  itemWidth: 320,
                  museumIds: museums
                      .map((museum) => museum.id)
                      .toList(),
                  images: museums
                      .map((museum) => museum.image)
                      .toList(),
                  titles: museums
                      .map((museum) => museum.name)
                      .toList(),

                  // OpenContainer -> Museum Details
                  onOpen: (museumId) {
                    return MuseumDetailsScreen(
                      museumId: museumId,
                    );
                  },
                );
              },
            ),

            SizedBox(height: height * 0.025),

            // Nearby Museums
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primaryColor,
                  size: 25,
                ),
                SizedBox(width: width * 0.01),
                Text(
                  localizations.near,
                  style: isDark
                      ? AppStyle.bold18White
                      : AppStyle.bold18Black,
                ),
              ],
            ),

            const SizedBox(height: 10),

            InkWell(
              onTap: () {
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.museumsDetailsScreen,
                );
              },
              child: ListViewWidget(
                size: 20,
                icon: Icons.location_on_outlined,
                style: AppStyle.bold14White,
                height: 120,
                itemWidth: 200,
                images: [
                  AppImage.grandMuseumImage,
                  AppImage.graecoRomanMuseumImage,
                  AppImage.islamicArtMuseumImage,
                ],
                titles: [
                  localizations.grand_egyption_museum,
                  localizations.graeco_roman_museum,
                  localizations.islamic_arts_museum,
                ],
              ),
            ),

            SizedBox(height: height * 0.025),

            // Featured Landmarks Title
            Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.primaryColor,
                  size: 25,
                ),
                SizedBox(width: width * 0.01),
                Text(
                  localizations.feature_landmarks,
                  style: isDark
                      ? AppStyle.bold18White
                      : AppStyle.bold18Black,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LandmarksList(),
                      ),
                    );
                  },
                  child: Text(
                    localizations.see_all,
                    style: AppStyle.bold14Primary,
                  ),
                ),
              ],
            ),

            // Featured Landmarks API
            FutureBuilder<List<LandmarkModel>>(
              future: landmarksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const SizedBox(
                    height: 171,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xffd4af37),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return SizedBox(
                    height: 171,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            color: Colors.grey,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Failed to load landmarks',
                            style: TextStyle(color: Colors.grey),
                          ),
                          TextButton(
                            onPressed: retryLandmarksLoading,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final landmarks = snapshot.data ?? [];

                if (landmarks.isEmpty) {
                  return const SizedBox(
                    height: 171,
                    child: Center(
                      child: Text('No featured landmarks found'),
                    ),
                  );
                }

                return ListViewWidget(
                  size: 30,
                  style: AppStyle.bold16White,
                  height: 171,
                  itemWidth: 320,

                  museumIds: landmarks
                      .map((landmark) => landmark.id)
                      .toList(),

                  images: landmarks.map((landmark) {
                    return landmark.images.isNotEmpty
                        ? landmark.images.first
                        : '';
                  }).toList(),

                  titles: landmarks
                      .map((landmark) => landmark.name)
                      .toList(),

                  // OpenContainer -> Landmark Details
                  onOpen: (landmarkId) {
                    return LandmarkDetailsScreen(
                      landmarkId: landmarkId,
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
