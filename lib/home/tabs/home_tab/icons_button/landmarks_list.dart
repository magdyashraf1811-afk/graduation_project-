import 'package:athaar_app/home/tabs/home_tab/icons_button/landmarks_details.dart';
import 'package:athaar_app/home/tabs/home_tab/model/landmark_model.dart';
import 'package:athaar_app/home/tabs/home_tab/model/landmark_service.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_routes.dart';
import 'package:athaar_app/utils/app_style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:animations/animations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

class LandmarksList extends StatefulWidget {
  const LandmarksList({super.key});

  @override
  State<LandmarksList> createState() => _LandmarksListState();
}

class _LandmarksListState extends State<LandmarksList> {
  late Future<List<LandmarkModel>> landmarksFuture;

  @override
  void initState() {
    super.initState();
    landmarksFuture = LandmarkService.getLandmarks();
  }

  void retryLoading() {
    setState(() {
      landmarksFuture = LandmarkService.getLandmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Landmarks List',style: AppStyle.bold20White,),

        leading: IconButton(
          onPressed: () {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.homeRouteScreen,
            );
          },
          icon: Icon(
            Icons.arrow_back_ios_new_outlined,
            color: AppColors.goldAccentColor,
          ),
        ),
      ),

      body: FutureBuilder<List<LandmarkModel>>(
        future: landmarksFuture,
        builder: (context, snapshot) {

          // Loading State
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 20),
              itemCount: 5,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(
                    top: 10,
                    bottom: 18,
                  ),
                  child: Center(
                    child: Shimmer.fromColors(
                      baseColor: const Color(0xFF252525),
                      highlightColor: const Color(0xFF555555),
                      child: Container(
                        width: 380,
                        height: 181,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }

          // Error State
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: Colors.white70,
                    size: 45,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to load landmarks',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: retryLoading,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldAccentColor,
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
            );
          }

          final landmarks = snapshot.data ?? [];

          // Empty State
          if (landmarks.isEmpty) {
            return const Center(
              child: Text(
                'No landmarks available',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          // Landmarks List
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 20),
            itemCount: landmarks.length,
            itemBuilder: (context, index) {
              final landmark = landmarks[index];

              final image = landmark.images.isNotEmpty
                  ? landmark.images.first
                  : '';

              return Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 18,
                ),
                child: Center(
                  child: OpenContainer(
                    transitionDuration: const Duration(
                      milliseconds: 700,
                    ),
                    transitionType:
                    ContainerTransitionType.fade,
                    closedElevation: 0,
                    openElevation: 0,
                    closedColor: Colors.transparent,
                    openColor:
                    Theme.of(context).scaffoldBackgroundColor,

                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),

                    openShape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),

                    // Open Landmark Details
                    openBuilder: (context, action) {
                      return LandmarkDetailsScreen(
                        landmarkId: landmark.id,
                      );
                    },

                    // Landmark Card
                    closedBuilder: (context, openContainer) {
                      return SizedBox(
                        width: 380,
                        height: 181,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 1.2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [

                                // Network Image + Shimmer
                                if (image.isNotEmpty)
                                  Image.network(
                                    image,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    loadingBuilder: (
                                        context,
                                        child,
                                        loadingProgress,
                                        ) {
                                      if (loadingProgress == null) {
                                        return child;
                                      }

                                      return Shimmer.fromColors(
                                        baseColor:
                                        const Color(0xFF252525),
                                        highlightColor:
                                        const Color(0xFF555555),
                                        period: const Duration(
                                          milliseconds: 1200,
                                        ),
                                        child: Container(
                                          color: Colors.white,
                                        ),
                                      );
                                    },
                                    errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                        ) {
                                      return Container(
                                        color:
                                        const Color(0xFF252525),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.account_balance_outlined,
                                          color: Color(0xFFD4AF37),
                                          size: 45,
                                        ),
                                      );
                                    },
                                  )
                                else
                                  Container(
                                    color: const Color(0xFF252525),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.account_balance_outlined,
                                      color: Color(0xFFD4AF37),
                                      size: 45,
                                    ),
                                  ),

                                // Dark Gradient
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.85),
                                      ],
                                    ),
                                  ),
                                ),

                                // Landmark Name
                                Positioned(
                                  left: 18,
                                  right: 18,
                                  bottom: 18,
                                  child: Text(
                                    landmark.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ).animate(
                delay: (index * 80).milliseconds,
              )
                  .fade(duration: 500.ms)
                  .slideX(
                begin: 0.3,
                duration: 500.ms,
              );
            },
          );
        },
      ),
    );
  }
}
