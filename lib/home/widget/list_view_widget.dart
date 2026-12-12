
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:animations/animations.dart';

import '../../providers/app_theme_provider.dart';
import '../../utils/app_colors.dart';

class ListViewWidget extends StatelessWidget {
  final double height;
  final double itemWidth;
  final double size;

  final List<String> titles;
  final List<String> images;
  final List<int>? museumIds;

  final IconData? icon;
  final TextStyle style;

  // Existing callback for normal cards
  final VoidCallback? onImageTap;

  // Existing callback
  final ValueChanged<int>? onMuseumTap;

  // New callback for OpenContainer navigation
  final Widget Function(int id)? onOpen;

  const ListViewWidget({
    super.key,
    required this.height,
    required this.size,
    required this.style,
    required this.itemWidth,
    required this.titles,
    required this.images,
    this.onImageTap,
    this.onMuseumTap,
    this.onOpen,
    this.museumIds,
    this.icon,
  })  : assert(titles.length == images.length),
        assert(museumIds == null || museumIds.length == images.length);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          final image = images[index];

          final isNetworkImage = image.startsWith('http');

          final card = _buildCard(
            context: context,
            index: index,
            image: image,
            isNetworkImage: isNetworkImage,
            themeProvider: themeProvider,
          );

          // OpenContainer for API Museums and Landmarks
          if (museumIds != null && onOpen != null) {
            return OpenContainer(
              transitionDuration: const Duration(milliseconds: 700),
              transitionType: ContainerTransitionType.fade,
              closedElevation: 0,
              openElevation: 0,
              closedColor: Colors.transparent,
              openColor: Colors.black,
              closedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              openShape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              closedBuilder: (context, openContainer) {
                return GestureDetector(
                  onTap: openContainer,
                  child: card,
                );
              },
              openBuilder: (context, action) {
                return onOpen!(museumIds![index]);
              },
            );
          }

          // Normal cards without OpenContainer
          return GestureDetector(
            onTap: () {
              if (museumIds != null && onMuseumTap != null) {
                onMuseumTap!(museumIds![index]);
              } else {
                onImageTap?.call();
              }
            },
            child: card,
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required int index,
    required String image,
    required bool isNetworkImage,
    required AppThemeProvider themeProvider,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      width: itemWidth,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(
          color: themeProvider.isDarkMode()
              ? AppColors.gold.withOpacity(0.90)
              : AppColors.darkGold.withOpacity(0.80),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          if (image.trim().isNotEmpty)
            isNetworkImage
                ? Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
            )
                : Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
            )
          else
            _buildPlaceholder(),

          // Bottom Title Overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      titles[index],
                      style: style,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (icon != null)
                    Icon(
                      icon,
                      size: size,
                      color: const Color(0xffd4af37),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Icon(
        Icons.museum_outlined,
        color: Color(0xffd4af37),
        size: 35,
      ),
    );
  }
}
