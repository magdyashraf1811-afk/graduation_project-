
import 'package:athaar_app/home/tabs/home_tab/model/landmark_model.dart';
import 'package:athaar_app/home/tabs/home_tab/model/landmark_service.dart';
import 'package:athaar_app/home/tabs/tickets_tab/book_your_visit_screen1.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class LandmarkDetailsScreen extends StatefulWidget {
  final int landmarkId;

  const LandmarkDetailsScreen({
    super.key,
    required this.landmarkId,
  });

  @override
  State<LandmarkDetailsScreen> createState() =>
      _LandmarkDetailsScreenState();
}

class _LandmarkDetailsScreenState
    extends State<LandmarkDetailsScreen> {
  int currentIndex = 0;

  late Future<LandmarkModel> landmarkFuture;

  @override
  void initState() {
    super.initState();
    landmarkFuture = LandmarkService.getLandmarkDetails(
      widget.landmarkId,
    );
  }

  void retryLoading() {
    setState(() {
      currentIndex = 0;
      landmarkFuture = LandmarkService.getLandmarkDetails(
        widget.landmarkId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_outlined,
            color: AppColors.goldAccentColor,
          ),
        ),
      ),

      body: SafeArea(
        child: FutureBuilder<LandmarkModel>(
          future: landmarkFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  color: AppColors.goldAccentColor,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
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
                        'Failed to load landmark details',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: retryLoading,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          AppColors.goldAccentColor,
                        ),
                        child: const Text(
                          'Retry',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text(
                  'No landmark data available',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final landmark = snapshot.data!;
            final images = landmark.images;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Landmark Images
                  SizedBox(
                    height: 260,
                    child: images.isEmpty
                        ? const Center(
                      child: Text(
                        'No images available',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    )
                        : PageView.builder(
                      itemCount: images.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Padding(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          child: ClipRRect(
                            borderRadius:
                            BorderRadius.circular(18),
                            child: Image.network(
                              images[index],
                              width: double.infinity,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, progress) {
                                if (progress == null) {
                                  return child;
                                }

                                return Center(
                                  child:
                                  CircularProgressIndicator(
                                    color: AppColors
                                        .goldAccentColor,
                                  ),
                                );
                              },
                              errorBuilder:
                                  (context, error, stackTrace) {
                                return Container(
                                  color: Colors.white10,
                                  child: const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      color: Colors.white54,
                                      size: 45,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Dots Indicator
                  if (images.length > 1)
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                            (index) {
                          final isSelected =
                              currentIndex == index;

                          return AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 250,
                            ),
                            margin:
                            const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            width: isSelected ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.goldAccentColor
                                  : Colors.white38,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          );
                        },
                      ),
                    ),

                  // Landmark Information
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          landmark.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.goldAccentColor
                                .withValues(alpha: 0.15),
                            borderRadius:
                            BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.goldAccentColor,
                            ),
                          ),
                          child: Text(
                            landmark.category,
                            style: TextStyle(
                              color: AppColors.goldAccentColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          landmark.description,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white70,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Additional Landmark Information
                        _buildInfo(
                          Icons.location_on_outlined,
                          '${landmark.address}, ${landmark.city}',
                        ),

                        const SizedBox(height: 14),

                        _buildInfo(
                          Icons.access_time,
                          landmark.openingHours,
                        ),

                        const SizedBox(height: 14),

                        _buildInfo(
                          Icons.confirmation_number_outlined,
                          '${landmark.startingPrice} ${landmark.currency}',
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),

      // Fixed Book Now Button - Same as Museums
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            16,
            10,
            16,
            18,
          ),
          color: Colors.black,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const BookYourVisitScreen1(
                      showBackButton: true,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                AppColors.goldAccentColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Book Now',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.goldAccentColor,
          size: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
