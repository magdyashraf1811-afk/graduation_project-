
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_theme_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';

class ListViewWidget extends StatelessWidget {
  final double height;
  final double itemWidth;
  final double size;
  final List<String> titles;
  final List<String> images;
  final List<int>? museumIds;

  final IconData? icon;
  final TextStyle style;

  // Existing callback
  final VoidCallback? onImageTap;

  // New callback for API museums
  final ValueChanged<int>? onMuseumTap;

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
    this.museumIds,
    this.icon,
  }) : assert(titles.length == images.length),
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

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              if (museumIds != null && onMuseumTap != null) {
                onMuseumTap!(museumIds![index]);
              } else {
                onImageTap?.call();
              }
            },
            child: Container(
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
                  if (image.trim().isNotEmpty)
                    isNetworkImage
                        ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.museum_outlined,
                            color: Color(0xffd4af37),
                            size: 35,
                          ),
                        );
                      },
                    )
                        : Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.museum_outlined,
                            color: Color(0xffd4af37),
                            size: 35,
                          ),
                        );
                      },
                    ),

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
            ),
          );
        },
      ),
    );
  }
}
